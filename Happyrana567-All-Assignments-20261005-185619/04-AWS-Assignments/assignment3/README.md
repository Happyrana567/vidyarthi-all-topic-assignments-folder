# AWS Assignment 3 - NGINX High Availability and Access Management

This AWS infrastructure provides a private NGINX reverse-proxy deployment with auto scaling, rolling upgrades, rollback, instance recovery, path-based routing and controlled access to S3.

## Assignment Overview

The infrastructure manages:

- Manual creation of V1 and V2 AMIs
- Rolling application upgrade and rollback
- CPU, network and request-based scaling
- Recovery of unhealthy application instances
- EC2-based Git operations and S3 image uploads
- Path-based routing through one ALB
- IAM and S3 environment permissions
- A utility for AMI creation, deployment and rollback

[Assignment question](assignment-03-question.md)

## Technologies Used

- Amazon VPC, EC2, AMIs and Security Groups
- EC2 Auto Scaling, CloudWatch and Application Load Balancer
- Amazon S3 and IAM
- CloudFront Origin Access Control
- Ubuntu, NGINX, Python, Git and AWS CLI

## Assignment Structure

```css
├── README.md
├── assignment-03-question.md
├── implementation
│   ├── manual-nginx-install.sh
│   ├── deploy.py
│   ├── http-load.py
│   ├── day5-iam-policy.json
│   ├── day5-bucket-policy.json
│   ├── day6-minimal-policy.json
│   └── cloudfront-distribution.json
├── evidence
└── screenshots
```

## Features Managed by the Infrastructure

### Application Version Management

Creates V1 and V2 AMIs through the manual workflow. The ASG was upgraded from V1 to V2 and rolled back to V1 before the deployment utility was created.

[Screenshot: Two AMIs](screenshots/02-two-manual-amis.png) · [Screenshot: Upgrade and rollback](screenshots/03-upgrade-and-rollback-successful.png)

### Auto Scaling Management

Tests each policy separately using real load:

- Average CPU utilization: 30% target
- Average Network In: 2,000,000 bytes target
- Average Network Out: 5,000,000 bytes target
- ALB requests: 30 requests per target per minute

Each policy automatically increased capacity from two to three instances, with three healthy targets verified.

[Screenshot: CPU scaling](screenshots/05-cpu-triggered-scale-out.png) · [Screenshot: Network In scaling](screenshots/06-network-in-triggered-scale-out.png) · [Screenshot: Network Out scaling](screenshots/10-network-out-and-unhealthy-replacement.png) · [Screenshot: Request-count scaling](screenshots/11-request-count-triggered-scale-out.png)

### Git and S3 Image Management

Clones image repositories on EC2 and uploads images to S3 using the EC2 instance role, without static access keys. The frontend loads images directly from S3.

[EC2 Git and S3 verification](evidence/05-nginx-v1-verified.txt)

### Instance Recovery

Stops NGINX inside an ASG instance to cause a failed health check. The ASG replaces the unhealthy instance and restores the required capacity.

[Screenshot: Unhealthy target](screenshots/07-nginx-stopped-unhealthy-target.png) · [Replacement evidence](evidence/40-unhealthy-replacement.json)

### Path-Based Routing

Uses one application server in each private subnet and a separate target group for each route:

- `/ninja1` displays image 1 from the first server
- `/ninja2` displays image 2 from the second server

Both routes use the same ALB DNS name.

[Screenshot: ninja1](screenshots/08-ninja1-first-private-server.png) · [Screenshot: ninja2](screenshots/09-ninja2-second-private-server.png)

### Access and S3 Permissions

- Restricts bastion SSH and ALB HTTP to the operator's public IP
- Allows private-server SSH only from the bastion
- Allows private-server HTTP only from the ALB
- Separates S3 objects into `prod` and `nonprod` prefixes
- Allows the dedicated IAM user to access nonprod and denies prod
- Permits environment-bucket data access only to root, the dedicated user and the NGINX role

The user restrictions were checked with IAM policy simulation; NGINX-role access was tested on EC2.

[Screenshot: Environment folders](screenshots/01-prod-nonprod-root-access.png) · [Nonprod allowed](evidence/04-iam-simulation-nonprod.json) · [Prod denied](evidence/04-iam-simulation-prod.json)

### CloudFront Configuration

Creates an Origin Access Control and a scoped IAM task user. Distribution creation was blocked by AWS account verification, so CDN delivery could not be completed. CloudFront requires OAC access configuration rather than attaching an EC2 instance profile.

[CloudFront error evidence](evidence/02-cloudfront-attempt.json)

### Deployment Utility

Provides the following operations through `deploy.py`:

- Create a versioned AMI
- Create an AMI and deploy it through a new launch-template version
- Perform a rolling deployment
- Roll back to a previous launch-template version
- Check ASG and refresh status

The utility defaults to a plan; `--apply` enables changes. Manual version changes and a live utility rollback with matching instances skipped were verified.

### How to Run

Ensure:

- Python 3 and AWS CLI are installed
- AWS CLI is authenticated to the intended account
- The manual AMI, upgrade and rollback workflow is complete
- The ASG, AMIs and launch template exist with the expected project tags

Preview a deployment:

```bash
python3 implementation/deploy.py deploy --account "$AWS_ACCOUNT_ID" --version 2
```

Apply the deployment:

```bash
python3 implementation/deploy.py deploy --account "$AWS_ACCOUNT_ID" --version 2 \
  --apply --record upgrade-record.json
```

Roll back:

```bash
python3 implementation/deploy.py rollback --account "$AWS_ACCOUNT_ID" --version 1 \
  --apply --record rollback-record.json
```
