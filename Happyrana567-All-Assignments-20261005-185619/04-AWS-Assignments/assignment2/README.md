# AWS Assignment 2 - Deployment Strategies with S3

This AWS deployment demonstrates application release strategies using EC2 instances, versioned AMIs, an Auto Scaling Group and an Application Load Balancer. Amazon S3 stores application images and deployment artifacts.

## Assignment Overview

The deployment covers:

- Recreate deployment using EC2 and AMIs
- Rolling deployment using an Auto Scaling Group
- Static image delivery from S3
- Versioned deployment artifacts in S3
- Canary traffic distribution
- Study of Recreate, Rolling, Blue-Green, A/B and Canary strategies

[Assignment question](assignment-02-question.md)

## Technologies Used

- Amazon EC2 and AMIs
- EC2 Auto Scaling and Application Load Balancer
- Amazon S3 and IAM
- Ubuntu, NGINX and Python
- Git and AWS CLI

## Assignment Structure

```css
├── README.md
├── assignment-02-question.md
├── implementation
│   ├── manual-nginx-install.sh
│   ├── manual-v2.sh
│   ├── nginx-boot.sh
│   └── asset-role-policy.json
├── evidence
└── screenshots
```

## Features Managed by the Infrastructure

### Deployment Strategies

- Recreate: stops the old deployment before starting its replacement
- Rolling: replaces application instances in batches
- Blue-Green: switches traffic between separate release environments
- A/B: routes user groups to different application variants
- Canary: sends a small traffic share to a new release before wider rollout

### Application and AMI Management

Installs NGINX as a reverse proxy to a local application service. Creates a V1 AMI, launches a V1 instance, updates that instance to V2 and creates the V2 AMI.

[Screenshot: V1 and V2 AMIs](screenshots/04-two-manual-amis.png)

### Recreate Deployment

Stops the old application instance and launches its replacement from the V2 AMI. Application access was verified after the expected deployment outage.

[Screenshot: Recreated V2 application](screenshots/05-recreated-v2-live.png)

### Rolling Deployment

Uses an ASG with minimum 2 and maximum 3 instances. Versioned launch templates reference the V1 and V2 AMIs. Instance refresh performs the rolling upgrade and rollback.

[Screenshot: ASG configuration](screenshots/06-asg-capacity-and-v1-template.png) · [Screenshot: Successful upgrade and rollback](screenshots/08-upgrade-and-rollback-successful.png)

### S3 Asset Management

Stores images and release archives in S3. EC2 instance roles provide temporary credentials, and the frontend fetches images directly from S3 using signed URLs.

[Screenshot: S3 folders](screenshots/01-s3-assets-and-artifacts.png) · [Screenshot: V1 page with S3 image](screenshots/03-nginx-v1-live.png)

### Canary Deployment

Uses weighted target groups to send 90% of traffic to V1 and 10% to V2. The test recorded 86 V1 responses and 14 V2 responses from 100 requests, with no errors. Observations were uploaded to S3.

[Request results](evidence/21-canary-observations.json) · [S3 upload evidence](evidence/24-canary-log-in-s3.txt)

### How to Run

Ensure:

- AWS CLI is authenticated
- Private networking, security groups, instance role and S3 bucket are configured
- Script bucket names and resource settings are updated
- Installation scripts are copied to their respective EC2 instances

Install the initial application on EC2:

```bash
sudo bash manual-nginx-install.sh
```

Create the V1 AMI and launch a clone. Update the clone before creating the V2 AMI:

```bash
sudo bash manual-v2.sh
```

Configure the ASG with the versioned launch templates and start a rolling update:

```bash
aws autoscaling start-instance-refresh \
  --region us-east-1 \
  --auto-scaling-group-name "$ASG_NAME" \
  --desired-configuration "LaunchTemplate={LaunchTemplateId=$LAUNCH_TEMPLATE_ID,Version=2}" \
  --preferences '{"MinHealthyPercentage":50,"MaxHealthyPercentage":100,"InstanceWarmup":60,"SkipMatching":true}'
```
