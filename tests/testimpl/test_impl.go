// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

package testimpl

import (
	"context"
	"os"
	"strings"
	"testing"

	"github.com/Azure/azure-sdk-for-go/sdk/azcore"
	"github.com/Azure/azure-sdk-for-go/sdk/azcore/arm"
	"github.com/Azure/azure-sdk-for-go/sdk/azcore/cloud"
	"github.com/Azure/azure-sdk-for-go/sdk/azidentity"
	"github.com/Azure/azure-sdk-for-go/sdk/resourcemanager/iothub/armiothub"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/launchbynttdata/lcaf-component-terratest/types"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

const (
	expectedRouteName    = "telemetry"
	expectedRouteSource  = "DeviceMessages"
	expectedCondition    = "$body.temperature > 20"
	expectedEndpointName = "events"
)

type routeContext struct {
	subscriptionID    string
	resourceGroupName string
	iothubName        string
	routeName         string
	id                string
	routeSource       string
	condition         string
	endpointNames     []string
	enabled           bool
}

func requireRouteContext(t *testing.T, ctx types.TestContext) (routeContext, armiothub.ResourceClientGetResponse) {
	t.Helper()

	subscriptionID := os.Getenv("ARM_SUBSCRIPTION_ID")
	require.NotEmpty(t, subscriptionID, "ARM_SUBSCRIPTION_ID must be set")

	opts := ctx.TerratestTerraformOptions()
	enabledText := terraform.OutputContext(t, context.Background(), opts, "enabled")
	rc := routeContext{
		subscriptionID:    subscriptionID,
		resourceGroupName: terraform.OutputContext(t, context.Background(), opts, "resource_group_name"),
		iothubName:        terraform.OutputContext(t, context.Background(), opts, "iothub_name"),
		routeName:         terraform.OutputContext(t, context.Background(), opts, "name"),
		id:                terraform.OutputContext(t, context.Background(), opts, "id"),
		routeSource:       terraform.OutputContext(t, context.Background(), opts, "route_source"),
		condition:         terraform.OutputContext(t, context.Background(), opts, "condition"),
		endpointNames:     terraform.OutputListContext(t, context.Background(), opts, "endpoint_names"),
		enabled:           enabledText == "true",
	}

	credential, err := azidentity.NewDefaultAzureCredential(nil)
	require.NoError(t, err, "Failed to create Azure credential")

	client, err := armiothub.NewResourceClient(subscriptionID, credential, &arm.ClientOptions{
		ClientOptions: azcore.ClientOptions{
			Cloud: cloud.AzurePublic,
		},
	})
	require.NoError(t, err, "Failed to create Azure IoT Hub client")

	hub, err := client.Get(context.Background(), rc.resourceGroupName, rc.iothubName, nil)
	require.NoError(t, err, "Failed to get IoT Hub from Azure API")
	require.NotNil(t, hub.Properties, "Azure IoT Hub properties must be present")
	require.NotNil(t, hub.Properties.Routing, "Azure IoT Hub routing properties must be present")

	return rc, hub
}

func findRoute(t *testing.T, routes []*armiothub.RouteProperties, name string) *armiothub.RouteProperties {
	t.Helper()

	for _, route := range routes {
		require.NotNil(t, route, "Azure IoT Hub route entry must be present")
		require.NotNil(t, route.Name, "Azure IoT Hub route name must be present")
		if strings.EqualFold(*route.Name, name) {
			return route
		}
	}

	require.FailNow(t, "Azure IoT Hub routing rules must include the example route "+name)
	return nil
}

func TestComposableComplete(t *testing.T, ctx types.TestContext) {
	t.Run("routeRuleMatchesTerraform", func(t *testing.T) {
		rc, hub := requireRouteContext(t, ctx)
		require.NotNil(t, hub.Properties.Routing.Routes, "Azure IoT Hub routes must be present")
		route := findRoute(t, hub.Properties.Routing.Routes, rc.routeName)

		require.NotNil(t, route.Source, "Azure IoT Hub route source must be present")
		assert.Equal(t, rc.routeSource, string(*route.Source), "Azure route source must match Terraform route_source output")
		assert.Equal(t, expectedRouteSource, rc.routeSource, "Example route source must be DeviceMessages")
		assert.Equal(t, expectedRouteName, rc.routeName, "Example route name must be telemetry")

		require.NotNil(t, route.Condition, "Azure IoT Hub route condition must be present")
		assert.Equal(t, rc.condition, *route.Condition, "Azure route condition must match Terraform condition output")
		assert.Equal(t, expectedCondition, rc.condition, "Example route condition must match test.tfvars")

		require.Len(t, route.EndpointNames, 1, "Azure IoT Hub allows exactly one endpoint name on a route")
		require.NotNil(t, route.EndpointNames[0], "Azure IoT Hub route endpoint name must be present")
		assert.Equal(t, rc.endpointNames, []string{*route.EndpointNames[0]}, "Azure endpoint name must match Terraform endpoint_names output")
		assert.Equal(t, []string{expectedEndpointName}, rc.endpointNames, "Example route must target the built-in events endpoint")

		require.NotNil(t, route.IsEnabled, "Azure IoT Hub route enabled flag must be present")
		assert.Equal(t, rc.enabled, *route.IsEnabled, "Azure route enabled flag must match Terraform enabled output")
		assert.True(t, rc.enabled, "Example route must be enabled")
	})
}

func TestComposableCompleteReadOnly(t *testing.T, ctx types.TestContext) {
	t.Run("routeIdentityAndHubNetworkMatchTerraform", func(t *testing.T) {
		rc, hub := requireRouteContext(t, ctx)

		expectedID := "/subscriptions/" + rc.subscriptionID + "/resourceGroups/" + rc.resourceGroupName + "/providers/Microsoft.Devices/IotHubs/" + rc.iothubName + "/routes/" + rc.routeName
		assert.Equal(t, strings.ToLower(expectedID), strings.ToLower(rc.id), "Terraform id must be the IoT Hub route resource ID")

		require.NotNil(t, hub.Name, "Azure IoT Hub name must be present")
		assert.Equal(t, rc.iothubName, *hub.Name, "Azure IoT Hub name must match Terraform iothub_name output")

		require.NotNil(t, hub.Properties.PublicNetworkAccess, "Azure IoT Hub public network access must be present")
		assert.Equal(t, armiothub.PublicNetworkAccessDisabled, *hub.Properties.PublicNetworkAccess, "Example IoT Hub must disable public network access")

		require.NotNil(t, hub.Properties.DisableLocalAuth, "Azure IoT Hub local authentication flag must be present")
		assert.True(t, *hub.Properties.DisableLocalAuth, "Example IoT Hub must disable local authentication")

		require.NotNil(t, hub.Properties.MinTLSVersion, "Azure IoT Hub minimum TLS version must be present")
		assert.Equal(t, "1.2", *hub.Properties.MinTLSVersion, "Example IoT Hub must require TLS 1.2")

		require.NotNil(t, hub.Identity, "Azure IoT Hub identity must be present")
		require.NotNil(t, hub.Identity.Type, "Azure IoT Hub identity type must be present")
		assert.Equal(t, armiothub.ResourceIdentityTypeSystemAssigned, *hub.Identity.Type, "Example IoT Hub must use a system-assigned managed identity")
	})
}
