# AWS & Terraform Assignment 04

## Objective:

The goal of this assignment is to design and implement infrastructure of your individual tool using Terraform IaC (Infrastructure as Code) based on your architecture diagram. You will follow best practices, manage the Terraform state file in S3, and ensure consistent provider versioning throughout your code.

## Steps:

## Create an Infrastructure Architecture Diagram:

- Design an architecture diagram that outlines the infrastructure components you   plan to create. This should include networking, servers, load balancers,  auto-scaling groups, and any other necessary components.
- Submit the architecture diagram for review and approval before moving to the   implementation phase.

## Implement the Infrastructure with Terraform:

- Based on the approved architecture diagram, write Terraform code to provision the infrastructure.
- Write static Terraform code to implement the infrastructure as per the reviewed architecture diagram.

## Good To Do:

Terraform State Management: Store the Terraform state file (tfstate) in an S3 bucket to enable remote state management.

## Create target group for each nginx server. (2 servers)

## Create Application load balancer.

- port 80 open of nginx server should only be accessible from your ALB.
- port 80 open of ALB should only be accessible from your public IP.
- ALB should only be accessible though your public IP none else.
- create listener rule so that {YOUR-ALB-DNS-NAME}/ninja1 should display welcome page of first ec2.
- create listener rule so that {YOUR-ALB-DNS-NAME}/ninja2 should display welcome page of second ec2.

## Push all the updated images of the webpage to S3 bucket defined folders through any EC2 instance and maintain repo on that server only.

## Day5:

Client asked for S3 service and bucket to be deployed in the US-East-1 region and segregate the folders with env names with proper restrictions.

## You need to create a IAM user and a S3 Bucket on any of the region, Kindly follow as mentioned below :

- Create 2 folders prod and nonprod inside that bucket.
- Upload any different image files inside both folders.
- Create a role for the above specific task and it should only be access S3 full access
- A bucket should only be accessible from your both root, IAM user and nginx application.
- Restrict the access of IAM user to not access prod folder but able to access the nonprod folder.
- Set IAM and bucket policies in such a way that it accomplished the above points.

## Day6:

Client facing issue with some policy in IAM. Earlier, he assigned one policy to S3, but if he assigned the same to CDN, then it showed an error. He called the devOps for this anonymous issue.

DevOps told him that it needs to be validated through a trust relationship in the IAM service

## suppose organization wants to get the page access quick, so you need to implement CDN and fetch the images through CDN instead S3, use same role in the CDN which you are using in EC2 without any modification of policy.

## Make your own IAM user and assign minimal permissions to yourself for this task.
