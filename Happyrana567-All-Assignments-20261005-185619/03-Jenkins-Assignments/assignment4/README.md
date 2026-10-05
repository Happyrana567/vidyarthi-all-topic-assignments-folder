# Jenkins Assignment-04 - Declarative Java CI Pipeline

This assignment uses a Jenkins Declarative Pipeline to check a Java Maven project, generate reports, publish an approved JAR artifact, and send Slack and email notifications.

## Assignment Question

Assignment 4:

Create a Declarative CI pipeline for java based project that contains various stages like

Code checkout

Run the below stages in parallel

Code stability.

Code quality analysis.

Code coverage analysis.

Generate a report for code quality & analysis.

Publish artifacts.

Send Slack and Email notifications.

The user should have the option to skip various scans in the build execution. Before publishing there should be an approval stage to be set in place to approve or deny the publication and if approved the step should execute and the user should be notified post successful/failed

## Assignment Overview

- Jenkins job: `assignment4-java-ci` (Pipeline, not Freestyle).
- Java project: [jenkins-docs/simple-java-maven-app](https://github.com/jenkins-docs/simple-java-maven-app).
- Source revision: `bffd953ff1ea7e0ae32fb7ee2f4b5221d1d96918`, pinned for repeatable builds.
- Compile/unit tests, Checkstyle analysis, and JaCoCo coverage execute in parallel using separate directories.
- Build parameters allow each check to be skipped independently.
- Reports are available in Jenkins. The application JAR is archived only after approval.
- Slack and email notifications report success, failure, or an aborted publication.

## Technologies Used

- Jenkins Declarative Pipeline and Git
- OpenJDK 21 and Apache Maven 3.9.9
- JUnit and Maven Surefire for unit tests
- Maven Checkstyle Plugin 3.6.0 for code-quality reports
- JaCoCo 0.8.12 for coverage
- Jenkins HTML Publisher, JUnit, Slack Notification, and Email Extension plugins

## Assignment Structure

```text
assignment4/
|-- Jenkinsfile
|-- README.md
`-- screenshots/
    |-- 01-build-parameters.png
    |-- 02-parallel-checks-completed.png
    |-- 03-publication-approval.png
    |-- 04-checkstyle-report.png
    |-- 05-jacoco-coverage-report.png
    |-- 06-unit-test-results.png
    |-- 07-archived-reports.png
    |-- 08-published-jar-artifact.png
    |-- 09-skip-scan-parameters.png
    |-- 10-scans-skipped-publication-denied.png
    |-- 11-controlled-failure-no-publication.png
    `-- 12-failure-notification-steps.png
```

The [Jenkinsfile](Jenkinsfile) is the pipeline source. The Java application is checked out from its public repository during the build, rather than copied into this assignment folder.

## CI Checks Implemented

### Code Checkout

The pipeline checks out the pinned Java project revision and stashes `pom.xml` and `src/` for the parallel stages. Each build uses its own `run-<build number>` directory. Existing assignment files and jobs are not changed.

### Parallel Stability, Quality, and Coverage

| Stage | Implementation | Verified result |
| --- | --- | --- |
| Code Stability | `mvn -B -ntp test` compiles and runs the existing JUnit tests. | Two tests passed; zero failures, errors, or skipped tests. |
| Code Quality | Maven Checkstyle generates HTML and XML reports using the default Sun rules. | Nine code-style findings are visible in the report. |
| Code Coverage | JaCoCo instruments the application, runs tests, and generates HTML/XML/CSV reports. | 55% instruction coverage; two of four executable lines covered. |

The stages use separate `stability`, `quality`, and `coverage` directories so their Maven build outputs do not overwrite each other.

Checkstyle is **report-only** in this assignment: findings remain visible, but there is no zero-violation quality gate. A successful scan stage means that analysis completed, not that the source has no findings. No minimum coverage threshold was specified or added. The upstream application and its tests were not rewritten to improve these figures.

### Skip Options

The **Build with Parameters** page provides:

| Parameter | Default | Purpose |
| --- | --- | --- |
| `RUN_STABILITY` | Checked | Run compilation and unit tests in the stability stage. |
| `RUN_QUALITY` | Checked | Generate the Checkstyle analysis. |
| `RUN_COVERAGE` | Checked | Run tests with JaCoCo coverage. |
| `DEMO_FAILURE` | Unchecked | Demonstrate the required failure-notification path without changing the application source. |

Unchecking a scan marks its stage as skipped. A skipped stage is not a passing scan. Coverage still runs its own tests when enabled, even if the separate stability stage is skipped. Packaging always compiles the application but does not repeat tests.

### Reports and Artifact Management

- **Code Quality** opens the Checkstyle HTML report.
- **Code Coverage** opens the JaCoCo HTML report.
- **Tests** displays JUnit results without double-counting the coverage-stage test run.
- **Build Artifacts** contains the generated reports and scan-selection summary.
- After approval, `target/my-app-1.0-SNAPSHOT.jar` is archived with a fingerprint and is downloadable from the build.

Storage is Jenkins-managed local build storage on this machine. Report archiving is separate from approval-controlled publication of the application JAR. Reports are retained even when publication is denied or a demonstration fails; the JAR is not published in those cases.

### Approval Before Publication

After packaging, **Approve Publication** pauses for input from the configured Jenkins user (`jenkins`, displayed as Happy Rana) or a Jenkins administrator.

- Select **APPROVE** and submit to archive the JAR.
- Select **DENY** and submit to abort the build without publishing the JAR.
- Aborting the input or allowing its 15-minute timeout to expire also prevents publication.

The JAR is generated before approval but is not exposed as a build artifact until approval is given. Publication here means Jenkins artifact archiving, not deployment to an application server or an external repository.

### Slack and Email Notifications

The pipeline reuses the existing Jenkins Slack and email configuration. Notifications contain the build result, approval decision, whether the JAR was published, and the build URL. Credentials remain in Jenkins and are not included in this folder.

Success, denial, and controlled-failure builds all completed their Slack and email steps. The merged recipient screenshot confirms the failure email for build `#5` and Slack messages for the approved success (`#3`), denied publication (`#4`), and controlled failure (`#5`). A separate screenshot of the successful build's email has not been captured.

## Verified Runs

| Build | Scenario | Result | Published JAR |
| --- | --- | --- | --- |
| `#3` | All checks enabled; publication approved | SUCCESS | Yes, downloadable and fingerprinted |
| `#4` | All three checks unchecked; publication denied | ABORTED | No |
| `#5` | Controlled failure demonstration, scans unchecked | FAILURE | No; packaging and approval were skipped |

Initial setup builds `#1` and `#2` preceded the final correction. Build `#1` had a pipeline syntax error; build `#2` completed checks but incorrectly skipped JAR publication. The corrected pipeline is demonstrated by builds `#3` through `#5`.

## Screenshot Evidence

| Step | Screenshot | What it demonstrates |
| --- | --- | --- |
| 1 | [Build parameters](screenshots/01-build-parameters.png) | Separate controls for stability, quality, coverage, and the optional failure demonstration. |
| 2 | [Completed parallel checks](screenshots/02-parallel-checks-completed.png) | Build `#3`: checkout, parallel checks, reports, approval, publication, and notification steps completed. |
| 3 | [Publication approval](screenshots/03-publication-approval.png) | Build `#3` pauses for an explicit publication decision; APPROVE is selected before submission. |
| 4 | [Checkstyle report](screenshots/04-checkstyle-report.png) | The HTML quality report lists nine findings, rather than hiding them behind a successful build status. |
| 5 | [JaCoCo coverage report](screenshots/05-jacoco-coverage-report.png) | The generated coverage report shows 55% instruction coverage. |
| 6 | [Unit-test results](screenshots/06-unit-test-results.png) | Jenkins displays both existing unit tests as passing. |
| 7 | [Archived reports](screenshots/07-archived-reports.png) | Build `#3` exposes quality, coverage, test results, and summary files as artifacts. |
| 8 | [Published JAR](screenshots/08-published-jar-artifact.png) | The approved build exposes the application JAR with download and fingerprint links. |
| 9 | [Skip-scan selection](screenshots/09-skip-scan-parameters.png) | All three scan options are unchecked for the skip demonstration. |
| 10 | [Skipped scans and denied publication](screenshots/10-scans-skipped-publication-denied.png) | Build `#4` skips the scans, denies publication, and skips the publishing stage. |
| 11 | [Controlled failure](screenshots/11-controlled-failure-no-publication.png) | Build `#5` deliberately fails and does not package or publish the JAR. |
| 12 | [Failure notification steps](screenshots/12-failure-notification-steps.png) | Jenkins shows successful Slack and email notification steps after the controlled failure. |
| 13 | [Gmail and Slack notifications](screenshots/13-gmail-slack-notifications.png) | Gmail shows the failure email for build `#5`. Slack shows approved success with JAR publication (`#3`), denied publication (`#4`), and failure without publication (`#5`). |

## Notification Screenshots Pending

The merged image above supplies the Slack success/failure and Gmail failure evidence. Only the following planned screenshot remains unavailable; its filename is not an existing file or a link.

| Planned filename | Expected evidence | Status |
| --- | --- | --- |
| `screenshots/14-email-success-notification.png` | Email received for the same successful build. | No screenshot captured |

After this image is supplied and inspected, its filename can be replaced with a relative link in the evidence table.

## How to Run

1. Open the existing Jenkins job `assignment4-java-ci` and select **Build with Parameters**.
2. Leave the three scan options checked for the normal assignment run. Leave `DEMO_FAILURE` unchecked.
3. Start the build and inspect **Pipeline Overview**, **Code Quality**, and **Code Coverage**.
4. At **Paused for Input**, choose APPROVE or DENY and submit the decision.
5. After approval, open **Build Artifacts > target** to download the JAR. Review the Slack and email notifications.

To recreate the job, create a **Pipeline** job, choose **Pipeline script**, and use the contents of [Jenkinsfile](Jenkinsfile) with the Groovy sandbox enabled. The first run initializes its parameters. The agent requires Git, Java 21 at `/usr/lib/jvm/java-21-openjdk-amd64`, Maven at `/opt/maven`, and access to GitHub and Maven Central. Adjust those environment paths, the approval user, and the email recipient for a different installation. Configure Slack and email in Jenkins before running; no extra server such as SonarQube is required for this Checkstyle-based implementation.

## References

- [Jenkins Declarative Pipeline syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [Maven Checkstyle Plugin](https://maven.apache.org/plugins/maven-checkstyle-plugin/usage.html)
- [JaCoCo Maven Plugin](https://www.jacoco.org/jacoco/trunk/doc/maven.html)
- [Jenkins Slack Pipeline step](https://www.jenkins.io/doc/pipeline/steps/slack/)
