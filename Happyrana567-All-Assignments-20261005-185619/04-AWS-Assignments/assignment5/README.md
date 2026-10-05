# Terraform Assignment 5 - Reusable Infrastructure Modules

This assignment implements a small AWS infrastructure using reusable Terraform modules for a VPC, subnets, a security group, and an EC2 instance. The root configuration connects the modules through input variables and outputs.

## Assignment Overview

The configuration provisions five resources in `us-east-1`:

- One VPC with DNS support and DNS hostnames enabled
- Two private subnets across two Availability Zones
- One security group with configurable traffic rules
- One private Ubuntu EC2 instance

The same subnet module is reused with `for_each` to create both subnets. Each module has its own resource definitions, variables, outputs, and provider requirements.

## Technologies Used

- Terraform `1.16.4`
- AWS provider `6.61.0`
- AWS VPC, Subnets, Security Groups, and EC2
- Ubuntu 24.04
- AWS CLI and Git

## Assignment Structure

```text
assignment5/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── main.tf
├── modules/
│   ├── instance/
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── variables.tf
│   │   └── versions.tf
│   ├── security_group/
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── variables.tf
│   │   └── versions.tf
│   ├── subnet/
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   ├── variables.tf
│   │   └── versions.tf
│   └── vpc/
│       ├── main.tf
│       ├── outputs.tf
│       ├── variables.tf
│       └── versions.tf
├── outputs.tf
├── provider.tf
├── screenshots/
│   ├── 01-preflight.png
│   ├── 02-modules-validation.png
│   ├── 03-terraform-plan.png
│   ├── 04-terraform-apply.png
│   ├── 05-aws-verification.png
│   └── 06-final-no-changes.png
├── variables.tf
└── versions.tf
```

## Features Managed by the Modules

### VPC Management

The `vpc` module creates the VPC using a configurable name, CIDR block, and tags. It exports the VPC ID and CIDR for use by other modules.

The assignment uses `10.50.0.0/16` with DNS support and DNS hostnames enabled.

### Subnet Management

The `subnet` module accepts the VPC ID, subnet CIDR, Availability Zone, name, and tags. The root module calls it once for each entry in the `subnets` map.

| Subnet key | CIDR | Availability Zone |
|---|---|---|
| `a` | `10.50.1.0/24` | `us-east-1a` |
| `b` | `10.50.2.0/24` | `us-east-1b` |

Both subnets have automatic public IP assignment disabled. This small private network uses the VPC's local routing; no internet gateway or NAT gateway is provisioned.

### Security Group Management

The `security_group` module accepts configurable ingress and egress rules and exports its security group ID.

The assignment configures:

- No inbound access
- Outbound traffic restricted to the VPC CIDR
- Security group attachment through the EC2 module's input variable

### EC2 Instance Management

The `instance` module accepts an AMI ID, instance type, subnet ID, security group IDs, tags, and a Spot-instance option.

- Instance type: `t3.micro`
- Operating system: Ubuntu 24.04
- Placement: subnet `a`
- Public IP: none
- Root storage: encrypted 8 GiB `gp3`
- Instance metadata: IMDSv2 required

This deployment uses a one-time Spot instance because the account's On-Demand vCPU quota was already fully used. Spot instances can be interrupted by AWS. The reusable instance module defaults to On-Demand; this assignment enables Spot through the root `use_spot` variable.

### Module Inputs and Outputs

The root configuration passes `module.vpc.id` to the subnet and security group modules. It then passes a subnet ID and the security group ID to the instance module.

Root outputs expose:

- `vpc_id`
- `subnet_ids`
- `security_group_id`
- `instance_id`
- `instance_private_ip`

Resource settings are configurable through `variables.tf`. The root pins Terraform and the AWS provider; child modules declare compatible provider requirements and inherit the root provider configuration.

### State and Version Control

This assignment uses Terraform's local backend. The optional S3 remote-state and DynamoDB locking setup is not included.

Keep the local state file when managing this deployment. `.gitignore` excludes state files, saved plans, provider caches, variable files, logs, and private keys. The provider lock file is included in version control.

### How to Run

Ensure:

- Terraform `1.16.4` and AWS CLI are installed
- AWS credentials are configured with permissions to create the resources
- The configured account is `178371640161` and the region is `us-east-1`
- Spot EC2 creation is permitted; AWS may create its EC2 Spot service-linked role on first use

From the repository root:

```bash
cd assignment5
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=assignment5.tfplan
terraform apply assignment5.tfplan
```

Inspect the module resources and outputs, then check for remaining changes:

```bash
terraform state list
terraform output
terraform plan
```

Defaults are defined in `variables.tf`. If changing the region, also supply suitable Availability Zones and an AMI for that region. Use `use_spot=false` when On-Demand capacity is available. The private instance is verified through AWS APIs.

## Verification and Screenshot Evidence

Exactly six screenshots were captured and inspected on 5 October 2026. All links below are relative to this README.

| Screenshot | Requirement evidenced |
|---|---|
| [01 - Preflight](screenshots/01-preflight.png) | AWS identity, region, repository branch/remote, Terraform version, and assignment scope |
| [02 - Modules and validation](screenshots/02-modules-validation.png) | Four reusable module directories, provider requirements, and successful validation |
| [03 - Terraform plan](screenshots/03-terraform-plan.png) | Plan to complete the remaining Spot EC2 after the network resources were created |
| [04 - Terraform apply](screenshots/04-terraform-apply.png) | Successful EC2 creation and outputs for all five managed resources |
| [05 - AWS verification](screenshots/05-aws-verification.png) | VPC, both subnets, security rules, running EC2, successful health checks, and encrypted storage |
| [06 - Final no-change plan](screenshots/06-final-no-changes.png) | Five module-managed resource addresses, valid configuration, and a no-change plan |
