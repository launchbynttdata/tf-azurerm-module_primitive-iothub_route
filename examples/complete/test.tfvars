route_name     = "telemetry"
route_source   = "DeviceMessages"
condition      = "$body.temperature > 20"
endpoint_names = ["events"]
enabled        = true
tags = {
  purpose = "terratest"
}
