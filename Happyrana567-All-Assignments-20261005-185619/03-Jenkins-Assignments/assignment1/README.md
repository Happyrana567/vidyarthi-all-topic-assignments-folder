# Jenkins Assignment-01 - Git Operations and Job Chaining

## Assignment Overview

This assignment demonstrates practical Jenkins automation using **Freestyle Projects**, **Git operations**, **parameterized builds**, **job chaining**, **Nginx web-server publishing**, and **Slack + Email notifications**.

The implementation is divided into two parts:

- **Part 1 — Git Operations:** One Jenkins job performs branch creation, branch listing, merge, rebase, and branch deletion.
- **Part 2 — File Creation & Publishing:** One parameterized job creates a file, and a second job automatically publishes that file through an Nginx web server.

A complete notification mechanism was also configured so that build failures generate **Slack + Email alerts**, while successful Part 2 execution generates **Slack + Email success notifications**.

---

## Technologies Used

| Component | Configuration |
|---|---|
| Operating System | Ubuntu Linux |
| Jenkins | 2.568.2 |
| Jenkins HTTP Port | `8081` |
| Java | 21.0.12 |
| Git | 2.34.1 |
| CI Tool | Jenkins Freestyle Projects |
| Version Control | Git |
| Web Server | Nginx |
| Email Provider | Gmail SMTP |
| Chat Notification | Slack |
| Slack Channel | `train-with-shubham` |

---

## Assignment Question

```text
Assignment 1

Part 1:-

Create a Jenkins job via which you will be able to perform the below operations & if any of the steps fail a Slack and Email notification should be sent:
Create a branch
List all branches
Merge one branch with another branch
Rebase one branch with another branch
Delete a branch

Part 2:-

Create a Jenkins job that takes input parameter string <Ninja Name> and it should -
Create a file
Add content in the file "<Ninja Name> from DevOps Ninja"

Create another Jenkins job that should -
Publish the file content created in job 1 using a web server

Configurations should be such that -
The second job must be triggered automatically only after completing the first job successfully.
If any steps fail, a Slack and Email notification should be sent.
If all jobs run successfully, Slack and Email notifications should be sent.
```

---

## Assignment Structure

Recommended assignment directory:

```text
assignment1/
├── part1-git/
│   └── README.md
│
├── part2-shared/
│   └── ninja.txt
│
├── screenshots/
│   ├── Screenshot_01_Part_1_execution_evidence.png
│   ├── Screenshot_02_Part1_Failure_Notifications_Slack_Email.png
│   ├── Screenshot_03_Part2_Create_File_Success.png
│   ├── Screenshot_04_Part2_Automatic_Job_Trigger_Configuration.png
│   ├── Screenshot_05_Part2_Job2_Publish_File_Success.png
│   ├── Screenshot_06_Part2_Nginx_Web_Server_File_Content.png
│   └── Screenshot_07_Part2_Success_Notifications_Slack_Email.png
│
└── README.md
```

---

## Features Implemented

## Implementation Architecture

```text
                         ┌──────────────────────────┐
                         │        Jenkins            │
                         │       Port :8081          │
                         └────────────┬─────────────┘
                                      │
                  ┌───────────────────┴───────────────────┐
                  │                                       │
                  ▼                                       ▼
       ┌─────────────────────┐                 ┌─────────────────────────┐
       │ Assignment1-Part1   │                 │ Assignment1-Part2       │
       │ Git-Operations       │                 │ Create-File             │
       └──────────┬──────────┘                 └────────────┬────────────┘
                  │                                         │
                  │ Git:                                    │ Creates
                  │ Create / List / Merge /                 │ ninja.txt
                  │ Rebase / Delete                         │
                  │                                         ▼
                  │                              ┌─────────────────────────┐
                  │                              │ assignment1/part2-shared│
                  │                              │       ninja.txt          │
                  │                              └────────────┬────────────┘
                  │                                           │
                  │                                           │ successful build
                  │                                           ▼
                  │                              ┌─────────────────────────┐
                  │                              │ Assignment1-Part2        │
                  │                              │ Publish-File             │
                  │                              └────────────┬────────────┘
                  │                                           │
                  │                                           │ copies file
                  │                                           ▼
                  │                              ┌─────────────────────────┐
                  │                              │ /var/www/html/ninja.txt │
                  │                              │        Nginx              │
                  │                              └────────────┬────────────┘
                  │                                           │
                  │                                           ▼
                  │                              http://localhost/ninja.txt
                  │
                  └─────────────────────────────────────────────────────────┐
                                                                            │
                                      Notifications                         │
                                                                            ▼
                         ┌──────────────────────────────────────────────────────┐
                         │                  Notification Layer                  │
                         │                                                      │
                         │       Failure → Slack + Email                       │
                         │       Success → Slack + Email                       │
                         └──────────────────────────────────────────────────────┘
```

---

## Part 1 — Git Operations

### 1. Repository Preparation

A dedicated Git repository was initialized for Part 1.

The repository was configured with:

```bash
git init
git config user.name "DevOps Ninja"
git config user.email "devops-ninja@example.com"
```

An initial commit was created and the primary branch was named:

```text
main
```

The initial commit used as the clean Jenkins reset point was:

```text
514cf91 Initial commit
```

---

### 2. Jenkins Job — `Assignment1-Part1-Git-Operations`

A Jenkins **Freestyle Project** was created with the name:

```text
Assignment1-Part1-Git-Operations
```

The job executes the Git workflow through an **Execute shell** build step.

The script is intentionally repeatable. Before performing the five operations, it returns the repository to the initial commit and removes any leftover temporary branches.

#### Operations performed

#### Step 1 — Create Branch

```bash
git checkout -b feature/ninja
```

Result:

```text
PASS: feature/ninja created
```

#### Step 2 — List All Branches

```bash
git branch
```

The build output confirms both:

```text
feature/ninja
main
```

#### Step 3 — Merge Branch

The workflow:

1. Updates `main`
2. Creates a commit
3. Adds a feature change on `feature/ninja`
4. Checks out `main`
5. Merges `feature/ninja`

Command:

```bash
git merge feature/ninja
```

Result:

```text
PASS: feature/ninja merged into main
```

#### Step 4 — Rebase Branch

A temporary branch named `rebase-source` is created.

A change is committed to the branch, a separate change is committed to `main`, and then:

```bash
git checkout rebase-source
git rebase main
```

Jenkins confirms:

```text
Successfully rebased and updated refs/heads/rebase-source.
PASS: rebase-source rebased onto main
```

#### Step 5 — Delete Branches

The temporary branches are deleted:

```bash
git branch -D feature/ninja
git branch -D rebase-source
```

Final verification shows only:

```text
* main
```

#### Final Jenkins Verification

The build prints:

```text
ALL 5 GIT OPERATIONS COMPLETED
BUILD SUCCESS
Finished: SUCCESS
```

#### Evidence — Screenshot 1

[Part 1 Git Operations Execution](./screenshots/Screenshot_01_Part_1_execution_evidence.png)

**What this proves:** The Jenkins console output provides execution evidence for the Git workflow, including branch creation/listing, merge, rebase, branch deletion, final branch state, and successful completion.

---

## Notification Configuration — Complete Setup Journey

Notification configuration was treated as a separate infrastructure setup rather than simply adding a post-build action. Both the **global Jenkins notification infrastructure** and the **job-level notification rules** were configured and verified.

---

## Email Notification Setup

### 1. Gmail Account Preparation

Because Gmail blocks normal password-based authentication for many external applications, the Gmail account was prepared for SMTP access.

#### Required Gmail security configuration

1. Open the Google Account security settings.
2. Enable **2-Step Verification**.
3. Open **App Passwords**.
4. Create an application password for Jenkins.
5. Use the generated App Password as the SMTP password.

> ⚠️ The Gmail App Password must never be committed to Git, README files, Jenkins shell scripts, or public repositories.

---

### 2. Jenkins — Extended E-mail Notification

Navigate to:

```text
Manage Jenkins
→ System
→ Extended E-mail Notification
```

SMTP configuration:

```text
SMTP Server : smtp.gmail.com
SMTP Port   : 465
Security    : SSL
TLS         : Disabled
```

A Jenkins credential was created for the Gmail SMTP authentication.

The SMTP credential is referenced from Jenkins rather than storing the password directly in the job configuration.

---

### 3. Jenkins — Standard E-mail Notification

The standard Jenkins **E-mail Notification** section was also configured.

Navigate to:

```text
Manage Jenkins
→ System
→ E-mail Notification
```

Configuration:

```text
SMTP Server : smtp.gmail.com
SMTP Port   : 465
Authentication : Enabled
Username       : Gmail account
Password       : Gmail App Password
SSL            : Enabled
TLS            : Disabled
```

#### Important troubleshooting performed

Initially, the standard E-mail Notification section was not configured correctly, causing Jenkins to attempt:

```text
localhost:25
```

This resulted in:

```text
Couldn't connect to host, port: localhost, 25
```

The configuration was corrected to Gmail SMTP:

```text
smtp.gmail.com:465
```

with SSL and SMTP authentication.

The Jenkins SMTP test subsequently returned:

```text
test email sent successfully
```

This confirmed that Jenkins could successfully communicate with Gmail's SMTP service.

---

### 4. Job-Level Email Notification

For the Jenkins jobs, navigate to:

```text
Job
→ Configure
→ Post-build Actions
→ Editable Email Notification
```

The failure trigger was configured as:

```text
Failure - Any
```

The recipient is the configured project recipient list.

For the successful Part 2 workflow, the success trigger was also enabled.

---

## Slack Notification Setup

### 1. Slack Workspace and Channel

The Jenkins notification target was selected as:

```text
train-with-shubham
```

This channel was used for Jenkins notifications rather than the other available batch channel.

---

### 2. Create a Slack App

The Slack application was created from the Slack API application management area.

Navigation:

```text
Slack API
→ Your Apps
→ Create New App
→ From an app manifest
```

The application was named:

```text
Jenkins
```

The application was then installed into the selected Slack workspace.

---

### 3. Slack OAuth Permissions

The Jenkins Slack application requires bot permissions for posting notifications and interacting with the target channel.

The important bot permissions include:

```text
channels:read
chat:write
files:write
```

The **Bot User OAuth Access Token** generated after installation is used by Jenkins.

The token should be stored securely and should never be written into the README or committed to source control.

---

### 4. Jenkins Global Slack Credential

Navigate to:

```text
Manage Jenkins
→ Credentials
→ System
→ Global credentials
→ Add Credentials
```

Credential type:

```text
Secret text
```

Credential ID:

```text
slack-bot-token
```

Description:

```text
Jenkins Slack Bot Token
```

The Slack **Bot User OAuth Access Token** is stored as the secret value.

---

### 5. Jenkins Global Slack Configuration

Navigate to:

```text
Manage Jenkins
→ System
→ Slack Notifications
```

The following configuration was used:

```text
Credential              : slack-bot-token
Default channel         : train-with-shubham
Custom Slack App Bot    : Enabled
```

The Slack connection was tested from Jenkins.

If the bot is not already a member of the target channel, it must be invited to:

```text
train-with-shubham
```

This is required for successful channel posting.

---

### 6. Job-Level Slack Notifications

For the Jenkins job:

```text
Job
→ Configure
→ Post-build Actions
→ Slack Notifications
```

The notification rules were configured to send:

- **Success notifications**
- **Every failure notification**

This allows the same Jenkins jobs to report their final status to Slack.

---

## Notification Failure Test

To verify that failure handling was not merely configured but actually executed, an intentional failure test was added after the Part 1 Git operations had completed successfully.

The build deliberately ended with:

```bash
exit 1
```

The Jenkins console reported:

```text
Build step 'Execute shell' marked build as failure
```

Jenkins then triggered:

```text
Email was triggered for: Failure - Any
Sending email for trigger: Failure - Any
```

Slack also detected the failed build and sent the configured failure notification.

#### Evidence — Screenshot 2

[Part 1 Failure Notifications](./screenshots/Screenshot_02_Part1_Failure_Notifications_Slack_Email.png)

**What this proves:** The intentional Jenkins failure generated both an Email notification and a Slack notification, demonstrating that the failure-notification requirement was actually tested.

---

## Part 2 — Job 1: Create File

### Jenkins Job

```text
Assignment1-Part2-Create-File
```

This job was configured as a **parameterized Freestyle Project**.

#### String Parameter

Parameter:

```text
Ninja Name
```

The parameter value used during verification was:

```text
happy
```

The job creates:

```text
/home/happy123/devops/Jenkins_35/assignment1/part2-shared/ninja.txt
```

with the content:

```text
happy from DevOps Ninja
```

The console verifies:

```text
Ninja Name: happy
File content:
happy from DevOps Ninja
FILE CREATION SUCCESS
Finished: SUCCESS
```

#### Evidence — Screenshot 3

[Part 2 Create File Success](./screenshots/Screenshot_03_Part2_Create_File_Success.png)

**What this proves:** Job 1 received the String Parameter, created the required file, wrote the required content, and completed successfully.

---

## Part 2 — Job 2: Publish File

### Jenkins Job

```text
Assignment1-Part2-Publish-File
```

Job 2 was configured to publish the file generated by Job 1.

The source file is:

```text
/home/happy123/devops/Jenkins_35/assignment1/part2-shared/ninja.txt
```

The web-server destination is:

```text
/var/www/html/ninja.txt
```

Nginx serves the file through:

```text
http://localhost/ninja.txt
```

---

## Automatic Job Chaining

Job 2 must not run independently as part of the required workflow. It must start automatically after Job 1 succeeds.

Navigate to:

```text
Assignment1-Part2-Publish-File
→ Configure
→ Build Triggers
```

Enable:

```text
Build after other projects are built
```

Project to watch:

```text
Assignment1-Part2-Create-File
```

Trigger condition:

```text
Trigger only if build is stable
```

This establishes the dependency:

```text
Assignment1-Part2-Create-File
              │
              │ SUCCESS / STABLE
              ▼
Assignment1-Part2-Publish-File
```

#### Evidence — Screenshot 4

[Automatic Job Trigger Configuration](./screenshots/Screenshot_04_Part2_Automatic_Job_Trigger_Configuration.png)

**What this proves:** Job 2 is configured to watch Job 1 and trigger only when Job 1 completes successfully/stably.

---

## Publishing Workflow

When Job 2 starts, it performs the following validation sequence:

#### 1. Verify Source File

Confirms that:

```text
/home/happy123/devops/Jenkins_35/assignment1/part2-shared/ninja.txt
```

exists.

#### 2. Copy File to Nginx Web Root

The file is copied to:

```text
/var/www/html/ninja.txt
```

#### 3. Verify Published Content

The file content is checked:

```text
happy from DevOps Ninja
```

#### 4. Verify Web Server

The Nginx web server is checked and the published file is requested through HTTP.

The Jenkins console reports:

```text
FILE PUBLISHED SUCCESSFULLY
WEB SERVER: NGINX
BUILD SUCCESS
Finished: SUCCESS
```

#### Evidence — Screenshot 5

[Part 2 Job 2 Publish Success](./screenshots/Screenshot_05_Part2_Job2_Publish_File_Success.png)

**What this proves:** Job 2 was automatically invoked from Job 1, verified the source file, copied it into the Nginx web root, verified the content, and completed successfully.

---

## Nginx Web Server Verification

The final file is available from the Nginx web server at:

```text
http://localhost/ninja.txt
```

The browser displays:

```text
happy from DevOps Ninja
```

#### Evidence — Screenshot 6

[Nginx Web Server File Content](./screenshots/Screenshot_06_Part2_Nginx_Web_Server_File_Content.png)

**What this proves:** The generated file is not only present on the filesystem but is actually being served over HTTP by Nginx.

---

## End-to-End Success Notification

After Job 1 completed successfully and automatically triggered Job 2, Job 2 completed the publishing workflow successfully.

The Job 2 console confirms:

```text
Started by upstream project "Assignment1-Part2-Create-File"
```

followed by:

```text
FILE PUBLISHED SUCCESSFULLY
WEB SERVER: NGINX
BUILD SUCCESS
```

Jenkins then triggered the configured success notifications:

```text
Email was triggered for: Success
Sending email for trigger: Success
```

and:

```text
[Slack Notifications] will send OnSuccessNotification
```

#### Evidence — Screenshot 7

[Part 2 Success Notifications](./screenshots/Screenshot_07_Part2_Success_Notifications_Slack_Email.png)

**What this proves:** The complete Part 2 workflow succeeded and Jenkins delivered the success notification through both Email and Slack.

---

## Requirement-to-Evidence Matrix

| Requirement | Implementation | Evidence |
|---|---|---|
| Create Git branch | `git checkout -b feature/ninja` | Screenshot 1 |
| List branches | `git branch` | Screenshot 1 |
| Merge branches | `git merge feature/ninja` | Screenshot 1 |
| Rebase branch | `git rebase main` | Screenshot 1 |
| Delete branches | `git branch -D ...` | Screenshot 1 |
| Failure notification | Intentional `exit 1` | Screenshot 2 |
| Slack failure alert | Jenkins Slack post-build action | Screenshot 2 |
| Email failure alert | Editable Email Notification | Screenshot 2 |
| String parameter | `Ninja Name` | Screenshot 3 |
| Create required file | `ninja.txt` | Screenshot 3 |
| Required file content | `<name> from DevOps Ninja` | Screenshot 3 |
| Automatic Job 2 trigger | Build after other projects are built | Screenshot 4 |
| Trigger only after successful Job 1 | Stable-build trigger selected | Screenshot 4 |
| Publish file | Copy to `/var/www/html/ninja.txt` | Screenshot 5 |
| Nginx web server | Nginx serves `/ninja.txt` | Screenshots 5–6 |
| Browser verification | HTTP response contains required text | Screenshot 6 |
| End-to-end success | Job 1 → Job 2 | Screenshots 5 & 7 |
| Slack success notification | Jenkins Slack notification | Screenshot 7 |
| Email success notification | Jenkins Email notification | Screenshot 7 |

---

## How to Run

Use the existing configured Jenkins jobs:

1. Run `Assignment1-Part1-Git-Operations` to execute the documented branch operations in its dedicated test repository.
2. Open `Assignment1-Part2-Create-File`, select **Build with Parameters**, and provide **Ninja Name**.
3. After the first job succeeds, confirm that `Assignment1-Part2-Publish-File` starts automatically.
4. Open `http://localhost/ninja.txt` on the Jenkins/Nginx host and verify the generated content.
5. Review the build console and the configured Slack channel and email inbox for the expected notifications.

The setup and troubleshooting details below and above describe the existing implementation; this README does not provision Jenkins jobs automatically.

## Security Notes

The following secrets were deliberately kept out of this repository:

- Gmail App Password
- Slack Bot User OAuth Access Token
- Jenkins credential secret values
- Any Slack application secret
- Any SMTP authentication password

Secrets are stored in Jenkins Credentials / Google-managed App Password storage rather than inside shell scripts or Git-tracked files.

---

## Troubleshooting Performed

### Jenkins could not access the Git repository

The Jenkins service account initially did not have sufficient filesystem traversal/access permissions for the user's project directory.

Access was granted to the Jenkins service account using Linux ACLs.

The Git repository also required Jenkins to be explicitly marked as a safe Git directory because Git detected different repository ownership.

---

### Jenkins Email Test Used `localhost:25`

Initial SMTP testing failed because the standard Jenkins E-mail Notification section was attempting to use:

```text
localhost:25
```

It was corrected to:

```text
smtp.gmail.com:465
SSL: enabled
SMTP authentication: enabled
```

The final SMTP test succeeded.

---

### Slack Authentication

Slack authentication was validated using the Jenkins Slack application's **Bot User OAuth Access Token** stored in a Jenkins **Secret text** credential.

The credential is referenced by ID:

```text
slack-bot-token
```

rather than exposing the token directly in the Jenkins job.

---
