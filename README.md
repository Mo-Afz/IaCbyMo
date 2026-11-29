# IaCbyMo

A modular Terraform configuration for a small Azure landing zone: a virtual network, a Linux virtual machine scale set (VMSS) and a baseline of Azure Policy guardrails. Each concern lives in its own reusable module.

## Contents

- [What it deploys](#what-it-deploys)
- [Architecture](#architecture)
- [Repository layout](#repository-layout)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Configuration](#configuration)
- [Security notes](#security-notes)
- [Examples](#examples)
- [Validation](#validation)

## What it deploys

| Module | Resources |
|---|---|
| `networking` | Virtual network, subnet, network security group with an SSH rule, subnet association |
| `compute` | Linux VMSS (Ubuntu 22.04 LTS) with SSH key authentication and no password login |
| `governance` | Three custom policy definitions, each assigned at resource group scope |

The governance module enforces the following at resource group scope:

| Policy | Effect |
|---|---|
| Deny Public IP Allocation | Blocks creation of public IP addresses |
| Require Resource Tags | Denies resources created with no tags |
| Restrict Locations to USA Regions | Denies resources outside `eastus`, `eastus2`, `centralus`, `southcentralus`, `westus` and `westus2` (configurable) |

Autoscaling rules and resource locks are not part of this configuration. The scale set runs a fixed number of instances, set by `instance_count`.

## Architecture

```mermaid
flowchart TB
    root["Root module (main.tf)"]
    root --> net["modules/networking"]
    root --> compute["modules/compute"]
    root --> gov["modules/governance"]
    net --> vnet["Virtual network and subnet"]
    net --> nsg["Network security group and SSH rule"]
    compute --> vmss["Linux virtual machine scale set"]
    gov --> pol["Policy definitions and assignments"]
```

The root module creates the resource group and passes its name, location and tags to every module. The governance module is applied after the compute module so that its deny policies cannot block the initial deployment.

## Repository layout

```text
.
|-- main.tf                      Root module: provider, resource group, module wiring
|-- variables.tf                 Root input variables
|-- outputs.tf                   Root outputs
|-- terraform.tfvars.example     Template for your own terraform.tfvars
|-- modules/
|   |-- networking/              Virtual network, subnet, NSG
|   |-- compute/                 Linux VM scale set
|   `-- governance/              Azure Policy definitions and assignments
|-- examples/
|   |-- sample-vmss/             Scale set with networking and governance
|   `-- simple-networking/       The networking module on its own
`-- .github/workflows/           Continuous validation
```

## Requirements

- Terraform 1.6.0 or later
- AzureRM provider 3.90 or later within the 3.x series (`~> 3.90`)
- Azure CLI, signed in with `az login`
- An Azure subscription where you can create resource groups and assign policy

## Quick start

```bash
git clone https://github.com/Mo-Afz/IaCbyMo.git
cd IaCbyMo

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set ssh_public_key.

az login
terraform init
terraform plan
terraform apply
```

Terraform loads `terraform.tfvars` automatically. To use a differently named file, pass it explicitly with `terraform apply -var-file="my.tfvars"`. Values in a variable file override the defaults in `variables.tf`.

To remove everything that was created:

```bash
terraform destroy
```

A scale set bills for as long as its instances exist, so destroy test deployments when you have finished with them.

## Configuration

`ssh_public_key` is the only required variable. All other variables have defaults.

| Variable | Default | Description |
|---|---|---|
| `ssh_public_key` | none (required) | SSH public key, `ssh-rsa` format, at least 2048 bits |
| `location` | `eastus` | Azure region |
| `resource_group_name` | `rg-IaCbyMo` | Resource group name |
| `vnet_name` | `vnet-main` | Virtual network name |
| `address_space` | `["10.0.0.0/16"]` | Virtual network address space |
| `subnet_name` | `subnet-main` | Subnet name |
| `subnet_prefixes` | `["10.0.1.0/24"]` | Subnet address prefixes |
| `nsg_name` | `nsg-ssh` | Network security group name |
| `ssh_source_prefix` | `VirtualNetwork` | Source allowed to reach port 22 (service tag or CIDR range) |
| `vmss_name` | `vmss-main` | Scale set name |
| `admin_username` | `azureuser` | Administrator username |
| `instance_count` | `2` | Number of scale set instances |
| `sku` | `Standard_DS1_v2` | Virtual machine size |
| `enable_premium` | `false` | Use `Premium_LRS` for the OS disk |
| `zones` | `["1", "2", "3"]` | Availability zones; use `[]` for regions without zones |
| `tags` | `project`, `managed_by` | Tags applied to all resources |

Outputs: `resource_group_name`, `vnet_name`, `subnet_id`, `nsg_id`, `vmss_name`, `policy_assignments`.

## Security notes

- **No public access by default.** The governance module denies public IP addresses, so scale set instances are reachable only from inside the virtual network, for example through Azure Bastion, a VPN or a jump host.
- **SSH is restricted to the virtual network.** The NSG rule uses the `VirtualNetwork` service tag. Do not set `ssh_source_prefix` to `*` or `0.0.0.0/0`.
- **Key authentication only.** Password login is disabled on the instances.
- **Keep secrets out of the repository.** Commit only the public half of an SSH key pair, and only as a variable value. Variable files (`*.tfvars`), Terraform state and common private key file names are excluded by `.gitignore`.
- **Tags are mandatory.** The `Require Resource Tags` policy denies untagged resources, so any resource you add to the resource group needs at least one tag.

## Examples

| Example | Description |
|---|---|
| [`examples/sample-vmss`](examples/sample-vmss) | Scale set with networking and governance, using the modules in this repository |
| [`examples/simple-networking`](examples/simple-networking) | The networking module on its own |

Each example is a self-contained root configuration:

```bash
cd examples/sample-vmss
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set ssh_public_key.

terraform init
terraform apply
```

## Validation

A GitHub Actions workflow runs `terraform fmt -check`, `terraform init` and `terraform validate` against the root configuration and both examples on every push. These checks cover formatting, syntax and provider schema. They do not run `plan` or `apply`, so a first deployment to a real subscription remains the definitive test.
