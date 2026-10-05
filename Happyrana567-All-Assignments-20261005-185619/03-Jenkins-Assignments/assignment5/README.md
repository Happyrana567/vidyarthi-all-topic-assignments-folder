# Jenkins Assignment 5 - Scripted CI Pipeline

This assignment implements a **Scripted Jenkins CI Pipeline** for a Java-based Maven application. The pipeline automates source code checkout, parallel code analysis, report generation, manual approval, artifact publishing, and Slack/Email notifications.

## Assignment Overview

The Scripted CI Pipeline provides:

- Source code checkout from GitHub
- Parallel execution of CI analysis
- Code stability analysis using SpotBugs
- Code quality analysis using Checkstyle
- Code coverage analysis using JaCoCo
- User-controlled options to skip individual scans
- CI analysis report generation
- Manual approval before artifact publication
- JAR artifact generation and publishing
- Slack and Email notifications for pipeline status

## Technologies Used

- Jenkins
- Jenkins Scripted Pipeline
- Java
- Maven
- Git / GitHub
- SpotBugs
- Checkstyle
- JaCoCo
- Slack Notification
- Email Extension Plugin

## Assignment Structure

```text
assignment5/
├── Jenkinsfile
├── README.md
├── java-app/
└── screenshots/
    ├── 01-build-parameters.png
    ├── 02-code-checkout.png
    ├── 03-parallel-stages.png
    ├── 04-code-stability.png
    ├── 05-code-quality.png
    ├── 06-code-coverage.png
    ├── 07-analysis-report.png
    ├── 08-approval-stage.png
    ├── 09-published-artifact.png
    └── 10-notifications.png
```

## Pipeline Features

### Build Parameters

The pipeline provides three Boolean parameters:

- `SKIP_STABILITY` - Skip SpotBugs stability analysis
- `SKIP_QUALITY` - Skip Checkstyle quality analysis
- `SKIP_COVERAGE` - Skip JaCoCo coverage analysis

By default, all parameters are `false`, so all three CI scans are executed.

### Code Checkout

The Java Maven application is checked out from the GitHub repository:

```text
https://github.com/jenkins-docs/simple-java-maven-app.git
```

### Parallel CI Checks

The following three analysis stages are executed in parallel:

- **Code Stability** - SpotBugs
- **Code Quality** - Checkstyle
- **Code Coverage** - JaCoCo

### Code Stability Analysis

SpotBugs performs static analysis of the Java application to identify potential bugs and stability issues.

### Code Quality Analysis

Checkstyle analyzes the Java source code for coding-standard and style issues.

### Code Coverage Analysis

JaCoCo executes the application's tests and generates code coverage information and reports.

### Generate Reports

After the parallel CI checks are completed, the pipeline displays the generated SpotBugs, Checkstyle, and JaCoCo analysis/report files.

### Approval Before Publishing

A manual approval stage is configured before artifact publication.

The authorized user can:

- **Approve Publication** - Continue to artifact publishing
- **Abort** - Stop the pipeline without publishing the artifact

### Publish Artifact

After approval, Maven packages the Java application:

```bash
mvn package -DskipTests
```

The generated JAR artifact is:

```text
target/my-app-1.0-SNAPSHOT.jar
```

The artifact is archived in Jenkins with fingerprinting enabled.

### Slack and Email Notifications

After successful artifact publication, Jenkins sends notifications through:

- Slack
- Email

The notification includes the job name, build number, build status, and build URL.

Failure notifications are also configured for genuine pipeline failures, while a manually aborted approval does not send a failure notification.

## Pipeline Flow

```text
Code Checkout
      |
      v
Parallel CI Checks
      |
      +---- Code Stability (SpotBugs)
      |
      +---- Code Quality (Checkstyle)
      |
      +---- Code Coverage (JaCoCo)
      |
      v
Generate Reports
      |
      v
Approval Before Publishing
      |
      v
Publish Artifact
      |
      v
Slack + Email Notifications
```

## How to Run

Ensure:

- Jenkins is running
- Java and Maven are installed
- Required Jenkins plugins are configured
- Slack integration is configured
- Email/SMTP configuration is available

Run the pipeline using:

1. Open the `Assignment-5-Scripted-CI` Jenkins job.
2. Click **Build with Parameters**.
3. Select any CI analysis that needs to be skipped.
4. Start the build.
5. Wait for the parallel CI checks and report generation.
6. Approve or abort artifact publication at the manual approval stage.
7. After approval, Jenkins publishes the JAR artifact.
8. Slack and Email notifications are sent after successful completion.


## Execution Proof

The following screenshots provide evidence of the assignment execution:

| **Screenshot** | **Description** |
|---|---|
| [01-build-parameters.png](screenshots/01-build-parameters.png) | Build parameters for running/skipping CI scans |
| [02-code-checkout.png](screenshots/02-code-checkout.png) | Successful source code checkout |
| [03-parallel-stages.png](screenshots/03-parallel-stages.png) | Parallel CI stages execution |
| [04-code-stability.png](screenshots/04-code-stability.png) | SpotBugs code stability analysis |
| [05-code-quality.png](screenshots/05-code-quality.png) | Checkstyle code quality analysis |
| [06-code-coverage.png](screenshots/06-code-coverage.png) | JaCoCo code coverage analysis |
| [07-analysis-report.png](screenshots/07-analysis-report.png) | Generated CI analysis reports |
| [08-approval-stage.png](screenshots/08-approval-stage.png) | Manual Approve/Abort publication stage |
| [09-published-artifact.png](screenshots/09-published-artifact.png) | Published and fingerprinted JAR artifact |
| [10-notifications.png](screenshots/10-notifications.png) | Successful Slack and Email notifications |

## Result

The Scripted CI Pipeline was successfully implemented and verified. All required CI stages executed successfully, reports were generated, artifact publication was protected by manual approval, the JAR artifact was published, and Slack and Email notifications were delivered.
