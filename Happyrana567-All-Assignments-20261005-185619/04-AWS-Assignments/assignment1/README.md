# AWS Assignment 1 - Load Balancer and Auto Scaling Group

This AWS infrastructure deploys a Spring 3 Hibernate application on private EC2 instances, with an Application Load Balancer and an Auto Scaling Group for application availability and scaling.

## Assignment Overview

The infrastructure is configured to ensure:

- Application servers run in private subnets
- Traffic is distributed through an Application Load Balancer
- An Auto Scaling Group manages application instances
- A NAT gateway provides outbound internet access
- A bastion host provides SSH access to private servers

[Assignment question](assignment-01-question.md)

## Technologies Used

- Amazon VPC, EC2 and Security Groups
- Application Load Balancer and EC2 Auto Scaling
- NAT Gateway and IAM
- Ubuntu, Java 11, Tomcat 9 and MariaDB
- Spring 3 Hibernate, Maven, Git, AWS CLI and Python

## Assignment Structure

```css
├── README.md
├── assignment-01-question.md
├── approved-architecture.png
├── implementation
│   ├── app-user-data.sh
│   ├── network.py
│   ├── a1_compute.py
│   └── aws_ops.py
├── evidence
└── screenshots
```

## Features Managed by the Infrastructure

### Network Management

Creates a VPC in `us-east-1` with two public and two private subnets across two Availability Zones. Public subnets host the load balancer and bastion; private subnets host the application servers.

[Architecture diagram](approved-architecture.png) · [Screenshot: VPC connections](screenshots/02-network-connections.png)

### Application Management

Builds and deploys the Spring 3 Hibernate application on Tomcat 9 with Java 11. Each application server uses a local MariaDB database.

[Screenshot: Application home](screenshots/06-spring-home.png) · [Screenshot: Employee database page](screenshots/05-live-employee-database.png)

### Load Balancing and Auto Scaling

Routes application traffic through the ALB to port 8080. The ASG uses minimum 2, desired 2 and maximum 4 instances. A CPU target-tracking policy is configured at 60%. A manual capacity increase from two to three instances was verified.

[Screenshot: Healthy targets](screenshots/04-healthy-spring-targets.png) · [Screenshot: Three ASG instances](screenshots/08-three-asg-instances.png)

### Access Management

- Restricts bastion SSH and ALB HTTP to the operator's public IP
- Allows private-server SSH only from the bastion security group
- Allows application traffic only from the ALB security group
- Provides outbound access through the NAT gateway

[Screenshot: Private servers and bastion](screenshots/03-private-ec2-and-bastion.png)

### How to Run

Ensure:

- AWS CLI and Python 3 are installed
- AWS CLI is authenticated to the intended account
- Region, operator IP and resource configuration are updated

Run network creation before compute creation:

```bash
cd assignment1/implementation
python3 network.py
python3 a1_compute.py
```
