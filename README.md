# tf-azurerm-module_primitive-iothub_route

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![License: CC BY-NC-ND 4.0](https://img.shields.io/badge/License-CC_BY--NC--ND_4.0-lightgrey.svg)](https://creativecommons.org/licenses/by-nc-nd/4.0/)

## Overview

This module manages one Azure IoT Hub route using `azurerm_iothub_route`. The route sends messages from one IoT Hub source to a single endpoint when the route query matches.

Do not define a `route` block on the parent `azurerm_iothub` when using this module. AzureRM stores both on the same hub routing collection, and using both produces a perpetual plan diff. The variable that maps to the provider argument `source` is named `route_source` because `source` is reserved by Terraform.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 3.117 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azurerm_iothub_route.iothub_route](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/iothub_route) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_condition"></a> [condition](#input\_condition) | IoT Hub query evaluated to decide whether a message matches this route. Null omits the argument so the provider default true is used. | `string` | `null` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Whether the route is enabled. Azure requires this value; there is no provider default. | `bool` | n/a | yes |
| <a name="input_endpoint_names"></a> [endpoint\_names](#input\_endpoint\_names) | Endpoint that receives messages matching this route. Azure IoT Hub currently allows exactly one endpoint name. Use events for the built-in endpoint. | `list(string)` | n/a | yes |
| <a name="input_iothub_name"></a> [iothub\_name](#input\_iothub\_name) | The name of the IoT Hub that owns this route. Changing this forces a new resource to be created. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | The name of the IoT Hub route. Changing this forces a new resource to be created. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | The name of the resource group that contains the IoT Hub. Changing this forces a new resource to be created. | `string` | n/a | yes |
| <a name="input_route_source"></a> [route\_source](#input\_route\_source) | The IoT Hub message source this route applies to. Mapped to the provider argument source. The variable is not named source because that name is reserved by Terraform. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_condition"></a> [condition](#output\_condition) | The IoT Hub query evaluated for this route. When condition is omitted, AzureRM stores the provider default true. |
| <a name="output_enabled"></a> [enabled](#output\_enabled) | Whether the IoT Hub route is enabled. |
| <a name="output_endpoint_names"></a> [endpoint\_names](#output\_endpoint\_names) | The endpoint name that receives messages matching this route. |
| <a name="output_id"></a> [id](#output\_id) | The Azure resource ID of the IoT Hub route. |
| <a name="output_iothub_name"></a> [iothub\_name](#output\_iothub\_name) | The name of the IoT Hub that owns this route. |
| <a name="output_name"></a> [name](#output\_name) | The name of the IoT Hub route. |
| <a name="output_resource_group_name"></a> [resource\_group\_name](#output\_resource\_group\_name) | The name of the resource group that contains the IoT Hub. |
| <a name="output_route_source"></a> [route\_source](#output\_route\_source) | The IoT Hub message source this route applies to. |
<!-- END_TF_DOCS -->

## Module Development

### Pre-Requisites

The following commands should be available on your system:

- `asdf` or `mise`
- `make`
- `python3` (for pre-commit)

Additionally, your `git` user and email must be configured. Run the `make configure` command from the root of the repository to ensure that you meet these requirements.

### Pre-Commit hooks

The [.pre-commit-config.yaml](.pre-commit-config.yaml) file defines `pre-commit` hooks for Terraform formatting, validation, documentation generation, and detect-secrets. Hooks are installed when you run `make configure`. Go linting runs via `make lint` in local development and CI, not via pre-commit.

### Terratest examples

Post-deploy tests in `tests/post_deploy_functional/` and `tests/post_deploy_functional_readonly/` target `examples/complete` via an explicit folder constant in each `main_test.go`. Adding another example (for example `examples/minimal`) requires a new test entry point or updating that constant; it is not picked up automatically.

### Local Validation

You should validate the changes you make to any module locally, prior to pushing your changes in a branch to GitHub.

1. Ensure that you have run `make configure` successfully.
2. Ensure you are signed into Microsoft Azure for the module under test in your current console session and are using an approved non-production subscription.
3. Run the Terraform and Golang linters:

```
make lint
```

4. Once linters pass, run integration tests (apply, test, destroy):

```
make test
```

The pre-commit validations, as well as the `make lint` and `make test` targets, are performed in CI. Running them locally before opening a PR helps ensure a smooth review.

### Review & Merge Process

Open a Pull Request to the default (`main`) branch. The PR title must follow [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/#specification) format to merge and to drive semantic versioning.

Ensure CI workflows pass, address review feedback, and obtain approvals required by `CODEOWNERS`.

### Automatic Updates

Shared configuration and workflow files are largely managed through [launch-terraform-skeleton](https://github.com/launchbynttdata/launch-terraform-skeleton). Avoid one-off edits to copied skeleton files in this repository unless necessary (for example `.gitignore` entries for generated artifacts). Use `copier check-update` / `copier update` when refreshing from the skeleton.

## Usage

See [examples/complete](examples/complete) for a full working example. `events` is the built-in IoT Hub endpoint, so the example does not create a storage account or embed a connection string.

```hcl
module "iothub_route" {
  source = "git::https://github.com/launchbynttdata/tf-azurerm-module_primitive-iothub_route.git?ref=<version>"

  name                = "telemetry"
  resource_group_name = module.resource_group.name
  iothub_name         = azurerm_iothub.hub.name
  route_source        = "DeviceMessages"
  condition           = "$body.temperature > 20"
  endpoint_names      = ["events"]
  enabled             = true
}
```
