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
