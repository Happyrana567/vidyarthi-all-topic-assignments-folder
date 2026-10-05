# Jenkins Assignment 6 - Ansible Shared Library

## Assignment Question

Create an Ansible Shared Library in Jenkins for your tool with the following steps:

- Clone
- User Approval
- Playbook Execution
- Notification

Required inputs for the Shared Library should be passed through a configuration file.

Example:

```properties
SLACK_CHANNEL_NAME=build-status
ENVIRONMENT=prod
CODE_BASE_PATH=env/prod
ACTION_MESSAGE=<channel message>
KEEP_APPROVAL_STAGE=true
```

## Assignment Overview

This Jenkins Shared Library provides a reusable way to execute an Ansible deployment pipeline with:

- Git Repository Clone
- User Approval
- Ansible Playbook Execution
- Slack Notification
- Configuration-based inputs

## Technologies Used

- Jenkins
- Jenkins Shared Library
- Ansible
- Groovy
- Git & GitHub
- Slack
- Linux

## Assignment Structure

```text
assignment6/
├── Jenkinsfile
├── ansible/
│   └── deploy.yml
├── config/
│   └── pipeline.properties
├── screenshots/
│   ├── 01-Global-Shared-Library-Configuration.png
│   ├── 02-Pipeline-SCM-Configuration.png
│   ├── 03-Pipeline-Configuration-Properties.png
│   ├── 04-Ansible-Shared-Library-Code.png
│   ├── 05-Jenkinsfile-Shared-Library-Invocation.png
│   ├── 06-Ansible-Deployment-Playbook.png
│   ├── 07-User-Approval-and-Ansible-Execution.png
│   ├── 08-Successful-Pipeline-Stage-View.png
│   └── 09-Slack-Notification-Success.png
└── shared-library/
    └── vars/
        └── ansiblePipeline.groovy
```

## Shared Library Workflow

### Clone

Clones the GitHub repository using Jenkins SSH credentials.

### User Approval

Pauses the pipeline for manual approval before deployment when:

```properties
KEEP_APPROVAL_STAGE=true
```

### Playbook Execution

Executes the Ansible playbook using values provided through the configuration file.

### Notification

Sends the deployment status and build information to the configured Slack channel.

## Configuration

Required pipeline inputs are stored in:

```text
config/pipeline.properties
```

```properties
SLACK_CHANNEL_NAME=train-with-shubham
ENVIRONMENT=prod
CODE_BASE_PATH=ansible
ACTION_MESSAGE=Ansible deployment completed
KEEP_APPROVAL_STAGE=true
PLAYBOOK_NAME=deploy.yml
```

## How to Run

Ensure:

- Jenkins is running
- Ansible and Git are installed
- Jenkins GitHub SSH credentials are configured
- Jenkins Shared Library is configured
- Slack integration is configured

Run the Jenkins job:

```text
Assignment-6-Ansible-Shared-Library
```

Click **Build Now** and approve the deployment when the **User Approval** stage appears.

## Screenshots

1. [01-Global-Shared-Library-Configuration.png](screenshots/01-Global-Shared-Library-Configuration.png)
2. [02-Pipeline-SCM-Configuration.png](screenshots/02-Pipeline-SCM-Configuration.png)
3. [03-Pipeline-Configuration-Properties.png](screenshots/03-Pipeline-Configuration-Properties.png)
4. [04-Ansible-Shared-Library-Code.png](screenshots/04-Ansible-Shared-Library-Code.png)
5. [05-Jenkinsfile-Shared-Library-Invocation.png](screenshots/05-Jenkinsfile-Shared-Library-Invocation.png)
6. [06-Ansible-Deployment-Playbook.png](screenshots/06-Ansible-Deployment-Playbook.png)
7. [07-User-Approval-and-Ansible-Execution.png](screenshots/07-User-Approval-and-Ansible-Execution.png)
8. [08-Successful-Pipeline-Stage-View.png](screenshots/08-Successful-Pipeline-Stage-View.png)
9. [09-Slack-Notification-Success.png](screenshots/09-Slack-Notification-Success.png)
