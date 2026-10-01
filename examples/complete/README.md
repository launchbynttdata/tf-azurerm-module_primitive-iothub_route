# Complete example: IoT Hub route

This example provisions a resource group and an IoT Hub, then creates one route with this primitive. The hub uses a system-assigned managed identity, disables public network access and local authentication, and requires TLS 1.2. The route sends device messages to the built-in `events` endpoint when `$body.temperature > 20`. No storage account or connection string is created.

The parent hub does not define a `route` block. Routes for this hub belong to `azurerm_iothub_route`.

Do not add a committed `provider.tf` in this example. The Makefile generates a gitignored `examples/complete/provider.tf` for `make test` and CI:

```hcl
provider "azurerm" {
  skip_provider_registration = true
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}
```

## Usage

```hcl
module "resource_names" {
  source  = "terraform.registry.launch.nttdata.com/module_library/resource_name/launch"
  version = "~> 2.0"

  for_each = var.resource_names_map

  logical_product_family  = var.product_family
  logical_product_service = var.product_service
  region                  = var.region
  class_env               = var.environment
  cloud_resource_type     = each.value.name
  instance_env            = var.environment_number
  instance_resource       = var.resource_number
  maximum_length          = each.value.max_length
  use_azure_region_abbr   = true
}

module "resource_group" {
  source  = "terraform.registry.launch.nttdata.com/module_primitive/resource_group/azurerm"
  version = "~> 2.0"

  name     = module.resource_names["resource_group"].minimal_random_suffix
  location = var.region

  tags = merge(var.tags, { resource_name = module.resource_names["resource_group"].standard })
}

locals {
  iothub_name = trim(replace(lower(module.resource_names["iothub"].minimal_random_suffix), "_", "-"), "-")
}

resource "azurerm_iothub" "hub" {
  name                          = local.iothub_name
  resource_group_name           = module.resource_group.name
  location                      = var.region
  public_network_access_enabled = false
  local_authentication_enabled  = false
  min_tls_version               = "1.2"

  sku {
    name     = "S1"
    capacity = 1
  }

  identity {
    type = "SystemAssigned"
  }

  tags = merge(var.tags, { resource_name = module.resource_names["iothub"].standard })

  depends_on = [module.resource_group]
}

module "iothub_route" {
  source = "../.."

  name                = var.route_name
  resource_group_name = module.resource_group.name
  iothub_name         = azurerm_iothub.hub.name
  route_source        = var.route_source
  condition           = var.condition
  endpoint_names      = var.endpoint_names
  enabled             = var.enabled

  depends_on = [azurerm_iothub.hub]
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 3.77, < 5.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_iothub_route"></a> [iothub\_route](#module\_iothub\_route) | ../.. | n/a |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | terraform.registry.launch.nttdata.com/module_primitive/resource_group/azurerm | ~> 2.0 |
| <a name="module_resource_names"></a> [resource\_names](#module\_resource\_names) | terraform.registry.launch.nttdata.com/module_library/resource_name/launch | ~> 2.0 |

## Resources

| Name | Type |
|------|------|
| [azurerm_iothub.hub](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/iothub) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_condition"></a> [condition](#input\_condition) | IoT Hub route query. Passed through to the module condition argument. Null uses the provider default true. | `string` | `"$body.temperature > 20"` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Whether the route is enabled. Passed through to the module enabled argument. | `bool` | `true` | no |
| <a name="input_endpoint_names"></a> [endpoint\_names](#input\_endpoint\_names) | Single endpoint that receives matching messages. Passed through to the module endpoint\_names argument. events is the built-in IoT Hub endpoint. | `list(string)` | <pre>[<br/>  "events"<br/>]</pre> | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment in which the resource should be provisioned like dev, qa, prod etc. | `string` | `"dev"` | no |
| <a name="input_environment_number"></a> [environment\_number](#input\_environment\_number) | The environment count for the respective environment. Defaults to 000. Increments in value of 1 | `string` | `"000"` | no |
| <a name="input_product_family"></a> [product\_family](#input\_product\_family) | (Required) Name of the product family for which the resource is created.<br/>    Example: org\_name, department\_name. | `string` | `"dso"` | no |
| <a name="input_product_service"></a> [product\_service](#input\_product\_service) | (Required) Name of the product service for which the resource is created.<br/>    For example, backend, frontend, middleware etc. | `string` | `"iot"` | no |
| <a name="input_region"></a> [region](#input\_region) | Azure Region in which the infra needs to be provisioned | `string` | `"eastus"` | no |
| <a name="input_resource_names_map"></a> [resource\_names\_map](#input\_resource\_names\_map) | A map of key to resource\_name that will be used by tf-launch-module\_library-resource\_name to generate resource names | <pre>map(object(<br/>    {<br/>      name       = string<br/>      max_length = optional(number, 60)<br/>    }<br/>  ))</pre> | <pre>{<br/>  "iothub": {<br/>    "max_length": 50,<br/>    "name": "iot"<br/>  },<br/>  "resource_group": {<br/>    "max_length": 50,<br/>    "name": "rg"<br/>  }<br/>}</pre> | no |
| <a name="input_resource_number"></a> [resource\_number](#input\_resource\_number) | The resource count for the respective resource. Defaults to 000. Increments in value of 1 | `string` | `"000"` | no |
| <a name="input_route_name"></a> [route\_name](#input\_route\_name) | Name of the IoT Hub route created by this primitive. Passed through to the module name argument. | `string` | `"telemetry"` | no |
| <a name="input_route_source"></a> [route\_source](#input\_route\_source) | IoT Hub message source for the route. Passed through to the module route\_source argument. | `string` | `"DeviceMessages"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the example resource group and IoT Hub. The route resource does not support tags. | `map(string)` | <pre>{<br/>  "purpose": "terratest"<br/>}</pre> | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_condition"></a> [condition](#output\_condition) | The IoT Hub query evaluated for this route. |
| <a name="output_enabled"></a> [enabled](#output\_enabled) | Whether the IoT Hub route is enabled. |
| <a name="output_endpoint_names"></a> [endpoint\_names](#output\_endpoint\_names) | The endpoint name that receives messages matching this route. |
| <a name="output_id"></a> [id](#output\_id) | The Azure resource ID of the IoT Hub route. |
| <a name="output_iothub_name"></a> [iothub\_name](#output\_iothub\_name) | The name of the IoT Hub that owns the route. |
| <a name="output_name"></a> [name](#output\_name) | The name of the IoT Hub route. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group that contains the IoT Hub. |
| <a name="output_route_source"></a> [route\_source](#output\_route\_source) | The IoT Hub message source this route applies to. |
<!-- END_TF_DOCS -->
