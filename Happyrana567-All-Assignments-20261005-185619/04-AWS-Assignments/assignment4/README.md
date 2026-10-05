# Terraform Assignment 4 - Redis Infrastructure with ALB

This assignment provisions Redis infrastructure on AWS using static Terraform code. It includes networking, a bastion host, private Redis EC2 instances, an internal Application Load Balancer (ALB), an Auto Scaling Group, S3 backups, and remote Terraform state.

The ALB routes HTTP requests to a status application running alongside Redis on each private instance. Administrators access Redis through the bastion host.

## Assignment Overview

The infrastructure is deployed in `us-east-1` and provides:

- A VPC with one public subnet and two private subnets across two Availability Zones
- A bastion host for administrative access
- Redis instances managed through a launch template and Auto Scaling Group
- An internal ALB with an HTTP listener and healthy status-application targets
- Security groups, a private network ACL, and encrypted instance volumes
- Redis authentication and scheduled snapshots stored in S3
- Separate S3 state keys for bootstrap and infrastructure, with state locking
- Consistent Terraform and provider versions
- A single-command provisioning script and verification utilities

Architecture: [ALB and Redis infrastructure diagram](architecture/alb-architecture.png)

## Technologies Used

- Terraform `1.16.4`
- AWS provider `6.61.0` and Random provider `3.7.2`
- AWS VPC, EC2, ALB, Auto Scaling, IAM, Systems Manager Parameter Store, and S3
- Ubuntu 24.04 and Redis
- Python 3, Bash, systemd, and AWS CLI
- Git

## Assignment Structure

```text
assignment4/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── architecture/
│   └── alb-architecture.png
├── bootstrap/
│   ├── .terraform.lock.hcl
│   ├── backend.tf
│   ├── main.tf
│   └── versions.tf
├── compute.tf
├── loadbalancer.tf
├── network.tf
├── outputs.tf
├── scripts/
│   ├── bastion.sh
│   ├── provision.py
│   ├── redis-status.service
│   ├── redis.sh.tftpl
│   ├── redis_status.py
│   └── verify.py
├── screenshots/
│   └── 01-preflight.png ... 12-http-authentication.png
├── security.tf
├── storage.tf
├── variables.tf
└── versions.tf
```

## Features Managed by Terraform

### Network Management

`network.tf` creates the VPC `10.0.0.0/16` and the following subnets:

| Subnet | CIDR | Availability Zone | Purpose |
|---|---|---|---|
| Public | `10.0.1.0/24` | `us-east-1a` | Bastion host and NAT Gateway |
| Private A | `10.0.2.0/24` | `us-east-1a` | Redis EC2 and ALB |
| Private B | `10.0.3.0/24` | `us-east-1b` | Redis EC2 and ALB |

The public route table uses an Internet Gateway. Private outbound internet traffic uses the NAT Gateway. A gateway VPC endpoint provides access to the Redis backup bucket in S3.

### Compute and Auto Scaling

`compute.tf` provisions a `t3.micro` bastion and a launch template for private `t3.micro` Redis instances.

- ASG minimum capacity: `2`
- Initial desired capacity: `2`
- Maximum capacity: `4`
- CPU target tracking: `60%`
- Automatic scale-in: disabled
- ASG health checks: EC2
- Redis instances have no public IP addresses, require IMDSv2, and use encrypted EBS volumes

Each instance runs a standalone Redis server. Replication and Redis Cluster are not configured. The scaling policy manages capacity after deployment; Terraform ignores subsequent desired-capacity changes.

### Application Load Balancer

`loadbalancer.tf` creates an internal ALB across both private subnets.

- Listener: HTTP port `80`
- Target group: HTTP port `8080`
- Health-check path: `/health`
- Target registration: Auto Scaling Group attachment

The Python status application checks local Redis using an authenticated PING and returns HTTP `200` when healthy or `503` when unavailable. The internal endpoint is accessed from the bastion host.

### Security and Access

`security.tf` restricts bastion SSH access to the administrator's supplied public IPv4 `/32`.

- Redis port `6379` and instance SSH are accessible from the bastion security group
- The ALB accepts HTTP from the bastion security group
- The status application accepts traffic from the ALB and bastion security groups
- A private NACL permits VPC traffic and the required outbound internet and return traffic

Redis uses a generated password stored as a Systems Manager SecureString parameter. The instance IAM role grants access to that parameter and the backup bucket. Private SSH keys stay outside the repository.

### Redis Installation and Backups

`scripts/redis.sh.tftpl` installs Redis, AWS CLI, the HTTP status application, and their systemd services. Redis uses AOF persistence and RDB snapshots.

The backup timer uploads an RDB snapshot to S3 daily at `02:00 UTC`, with an initial backup during installation. Objects are stored under each node's hostname. The backup bucket has versioning, encryption, public-access blocking, and an HTTPS-only bucket policy.

### Terraform State and Version Management

The `bootstrap/` stack manages the state bucket. Both stacks use the S3 backend with encryption and native lock files:

- Bootstrap state: `assignment4/bootstrap.tfstate`
- Infrastructure state: `assignment4/infrastructure.tfstate`

Terraform and provider versions are pinned, and both provider lock files are included. Local state, saved plans, provider caches, logs, and private keys are excluded from Git.

### How to Run

Ensure:

- Terraform `1.16.4`, Python 3, and AWS CLI are installed
- AWS credentials have the required permissions in the configured assignment account `178371640161`
- An SSH key pair exists; the default public key is `~/.ssh/id_rsa.pub`
- You know your current public IPv4 address

From the repository root, enter the assignment directory:

```bash
cd assignment4
```

Run the provisioning script, replacing the example address with your public IPv4 `/32`:

```bash
python3 scripts/provision.py --admin-cidr YOUR_PUBLIC_IPV4/32
```

The script validates the account and inputs, bootstraps the state bucket when absent, initializes both stacks, and applies Terraform automatically. It then verifies networking, security, ALB targets, and remote state. It waits up to 20 minutes for healthy ALB targets during instance initialization.

For a different public key, add `--ssh-public-key /path/to/key.pub`. Resource names, bucket names, region, and account guard are configured for this assignment.

Additional verification commands:

```bash
python3 scripts/verify.py network
python3 scripts/verify.py security
python3 scripts/verify.py loadbalancer
python3 scripts/verify.py http
python3 scripts/verify.py redis
python3 scripts/verify.py storage
python3 scripts/verify.py state
```

The `http` and `redis` checks use `~/.ssh/id_rsa` through the bastion. The `redis` check writes a validation key and uploads snapshots. Verification currently expects two healthy nodes; run it at the assignment's two-node baseline.

## Verification and Screenshot Evidence

The following 12 screenshots were inspected and refreshed on 5 October 2026. They show the final ALB configuration and current verification results.

| Screenshot | Requirement evidenced |
|---|---|
| [01 - Preflight](screenshots/01-preflight.png) | AWS identity, region, Git branch/remote, Terraform and provider versions |
| [02 - Bootstrap plan](screenshots/02-bootstrap-plan.png) | Valid bootstrap configuration and a no-change plan |
| [03 - Remote state](screenshots/03-bootstrap-remote-state.png) | Both S3 state objects, bucket versioning, encryption, and blocked public access |
| [04 - Infrastructure plan](screenshots/04-infrastructure-plan.png) | Valid final infrastructure configuration and a no-change plan |
| [05 - Provisioning](screenshots/05-alb-deployment.png) | Successful repeat provisioning with zero changes and infrastructure outputs |
| [06 - Network](screenshots/06-network.png) | VPC/subnet CIDRs, Availability Zones, route tables, NAT, and S3 endpoint |
| [07 - Security](screenshots/07-security.png) | Restricted SSH, Redis and HTTP ingress, and private NACL rules |
| [08 - ALB and ASG](screenshots/08-alb-asg.png) | Active internal ALB, two healthy private targets, ASG capacity, and scaling policy |
| [09 - Redis functionality](screenshots/09-redis-functional.png) | Authenticated PING, SET/GET, running services, and snapshot integrity on both nodes |
| [10 - S3 backups](screenshots/10-s3-backups.png) | Protected buckets and actual backup objects from both Redis nodes |
| [11 - Final state](screenshots/11-state-no-changes.png) | Remote state and no-change results for both Terraform stacks |
| [12 - HTTP and authentication](screenshots/12-http-authentication.png) | HTTP health responses through the ALB and Redis password enforcement |

The provisioning workflow was exercised against the existing deployment. A fresh rebuild, forced instance replacement, and load-driven scale-out were not performed during this verification.
