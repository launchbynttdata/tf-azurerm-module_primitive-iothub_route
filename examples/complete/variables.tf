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

variable "product_family" {
  description = <<EOF
    (Required) Name of the product family for which the resource is created.
    Example: org_name, department_name.
  EOF
  type        = string
  default     = "dso"
}

variable "product_service" {
  description = <<EOF
    (Required) Name of the product service for which the resource is created.
    For example, backend, frontend, middleware etc.
  EOF
  type        = string
  default     = "iot"
}

variable "environment" {
  description = "Environment in which the resource should be provisioned like dev, qa, prod etc."
  type        = string
  default     = "dev"
}

variable "environment_number" {
  description = "The environment count for the respective environment. Defaults to 000. Increments in value of 1"
  type        = string
  default     = "000"
}

variable "resource_number" {
  description = "The resource count for the respective resource. Defaults to 000. Increments in value of 1"
  type        = string
  default     = "000"
}

variable "region" {
  description = "Azure Region in which the infra needs to be provisioned"
  type        = string
  default     = "eastus"
}

variable "resource_names_map" {
  description = "A map of key to resource_name that will be used by tf-launch-module_library-resource_name to generate resource names"
  type = map(object(
    {
      name       = string
      max_length = optional(number, 60)
    }
  ))
  default = {
    resource_group = {
      name       = "rg"
      max_length = 50
    }
    iothub = {
      name       = "iot"
      max_length = 50
    }
  }
}

variable "route_name" {
  type        = string
  description = "Name of the IoT Hub route created by this primitive. Passed through to the module name argument."
  default     = "telemetry"
}

variable "route_source" {
  type        = string
  description = "IoT Hub message source for the route. Passed through to the module route_source argument."
  default     = "DeviceMessages"
}

variable "condition" {
  type        = string
  description = "IoT Hub route query. Passed through to the module condition argument. Null uses the provider default true."
  default     = "$body.temperature > 20"
}

variable "endpoint_names" {
  type        = list(string)
  description = "Single endpoint that receives matching messages. Passed through to the module endpoint_names argument. events is the built-in IoT Hub endpoint."
  default     = ["events"]
}

variable "enabled" {
  type        = bool
  description = "Whether the route is enabled. Passed through to the module enabled argument."
  default     = true
}

variable "tags" {
  description = "Tags applied to the example resource group and IoT Hub. The route resource does not support tags."
  type        = map(string)
  default = {
    purpose = "terratest"
  }
}
