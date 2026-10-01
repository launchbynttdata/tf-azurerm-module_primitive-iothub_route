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

variable "name" {
  type        = string
  description = "The name of the IoT Hub route. Changing this forces a new resource to be created."

  validation {
    condition     = can(regex("^[-_.a-zA-Z0-9]{1,64}$", var.name))
    error_message = "name must be 1 to 64 characters and may contain only letters, numbers, periods, underscores, and hyphens."
  }
}

variable "resource_group_name" {
  type        = string
  description = "The name of the resource group that contains the IoT Hub. Changing this forces a new resource to be created."

  validation {
    condition     = length(trimspace(var.resource_group_name)) > 0 && length(var.resource_group_name) <= 90
    error_message = "resource_group_name must be a non-empty resource group name of at most 90 characters."
  }
}

variable "iothub_name" {
  type        = string
  description = "The name of the IoT Hub that owns this route. Changing this forces a new resource to be created."

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{1,48}[a-zA-Z0-9]$", var.iothub_name))
    error_message = "iothub_name must be 3 to 50 characters, contain only letters, numbers, and hyphens, and must not start or end with a hyphen."
  }
}

variable "route_source" {
  type        = string
  description = "The IoT Hub message source this route applies to. Mapped to the provider argument source. The variable is not named source because that name is reserved by Terraform."

  validation {
    condition = contains([
      "DeviceConnectionStateEvents",
      "DeviceJobLifecycleEvents",
      "DeviceLifecycleEvents",
      "DeviceMessages",
      "DigitalTwinChangeEvents",
      "Invalid",
      "TwinChangeEvents",
    ], var.route_source)
    error_message = "route_source must be one of DeviceConnectionStateEvents, DeviceJobLifecycleEvents, DeviceLifecycleEvents, DeviceMessages, DigitalTwinChangeEvents, Invalid, or TwinChangeEvents."
  }
}

variable "condition" {
  type        = string
  description = "IoT Hub query evaluated to decide whether a message matches this route. Null omits the argument so the provider default true is used."
  default     = null

  validation {
    condition     = var.condition == null ? true : (length(trimspace(var.condition)) > 0)
    error_message = "condition must be null or a non-empty IoT Hub route query. Use true to match every message from route_source."
  }
}

variable "endpoint_names" {
  type        = list(string)
  description = "Endpoint that receives messages matching this route. Azure IoT Hub currently allows exactly one endpoint name. Use events for the built-in endpoint."

  validation {
    condition     = length(var.endpoint_names) == 1 ? length(trimspace(var.endpoint_names[0])) > 0 : false
    error_message = "endpoint_names must contain exactly one non-empty endpoint name."
  }
}

variable "enabled" {
  type        = bool
  description = "Whether the route is enabled. Azure requires this value; there is no provider default."
}
