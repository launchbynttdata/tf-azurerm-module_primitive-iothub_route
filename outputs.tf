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

output "id" {
  description = "The Azure resource ID of the IoT Hub route."
  value       = azurerm_iothub_route.iothub_route.id
}

output "name" {
  description = "The name of the IoT Hub route."
  value       = azurerm_iothub_route.iothub_route.name
}

output "resource_group_name" {
  description = "The name of the resource group that contains the IoT Hub."
  value       = azurerm_iothub_route.iothub_route.resource_group_name
}

output "iothub_name" {
  description = "The name of the IoT Hub that owns this route."
  value       = azurerm_iothub_route.iothub_route.iothub_name
}

output "route_source" {
  description = "The IoT Hub message source this route applies to."
  value       = azurerm_iothub_route.iothub_route.source
}

output "condition" {
  description = "The IoT Hub query evaluated for this route. When condition is omitted, AzureRM stores the provider default true."
  value       = azurerm_iothub_route.iothub_route.condition
}

output "endpoint_names" {
  description = "The endpoint name that receives messages matching this route."
  value       = azurerm_iothub_route.iothub_route.endpoint_names
}

output "enabled" {
  description = "Whether the IoT Hub route is enabled."
  value       = azurerm_iothub_route.iothub_route.enabled
}
