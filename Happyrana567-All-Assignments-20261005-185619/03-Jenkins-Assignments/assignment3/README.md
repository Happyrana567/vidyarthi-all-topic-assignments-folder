# Jenkins Assignment-03 - CI Checks, Reports, and Failure Notifications

This assignment demonstrates Jenkins Freestyle jobs for credential scanning, unit testing, coverage generation, and dependency scanning across Python, GoLang, and Java repositories. Reports are archived in Jenkins, and a deliberately failing demo job demonstrates email and Slack notifications.

## Assignment Question

Assignment - 03

Perform CI checks on three Repositories using Jenkins, store reports, manage artifacts, and set up failure notifications.

API Repositories:

- Python:- https://github.com/OT-MICROSERVICES/attendance-api
- GoLang:- https://github.com/OT-MICROSERVICES/employee-api
- Java:- https://github.com/opstree/spring3hibernate.git

Jenkins Freestyle Jobs:

Create separate jobs for each check.
Configure to pull repositories from GitHub.
Implement Generic & Advance CI Checks (eg: Credential Scanning, Unit Testing, Code Coverage, Dependency, etc.)
Store and access reports within Jenkins.
Choose local or remote storage for artifacts.
Configure email, Slack, notifications on CI check failures.

## Assignment Overview

- Three CI jobs per language: credential scanning, unit testing, and dependency checking.
- Coverage generation runs within the unit-test jobs.
- GitHub checkout supplies the application source for the checks.
- Jenkins archives report files and exposes them through build artifact links.
- A separate `notification-test` Freestyle job intentionally fails to demonstrate email and Slack delivery.

## Technologies Used

- Jenkins Freestyle jobs and Git
- Gitleaks for credential scanning
- Python, pytest, and coverage reporting
- Java, Maven Surefire, and JaCoCo
- Go testing and coverage tools
- pip-audit, Java Dependency-Check, and govulncheck
- Email and Slack notifications

## Assignment Structure

```text
assignment3/
|-- README.md
`-- screenshots/
    |-- 01-python-credential-scan-console.png
    |-- 02-python-credential-scan-artifacts.png
    |-- 03-python-unit-test-console.png
    |-- 04-python-unit-test-artifacts.png
    |-- 05-python-dependency-check-console.png
    |-- 06-python-dependency-check-artifacts.png
    |-- 07-golang-credential-scan-console.png
    |-- 08-golang-credential-scan-artifacts.png
    |-- 09-golang-unit-test-console.png
    |-- 10-golang-unit-test-artifacts.png
    |-- 11-golang-dependency-check-console.png
    |-- 12-golang-dependency-check-artifacts.png
    |-- 13-java-credential-scan-console.png
    |-- 14-java-credential-scan-artifacts.png
    |-- 15-java-unit-test-console.png
    |-- 16-java-unit-test-artifacts.png
    |-- 17-java-dependency-check-console.png
    |-- 18-java-dependency-check-artifacts.png
    `-- 19-failure-notifications-email-slack.png
```

## CI Checks Implemented

### Credential Scanning

Gitleaks scans the repositories and produces JSON reports. Python and Go scans report no leaks; the captured Java scan reports three findings. The Java build still finishes successfully because findings are allowed without failing the build. This is report-only behavior, not proof that the repository is free of secrets.

### Unit Testing and Code Coverage

- Python: 21 tests passed, one deselected, and one warning. Test-result XML and HTML/XML coverage files are generated and archived.
- Java: three tests passed with zero failures or errors. JaCoCo report generation is visible in the console, and Surefire reports are available as Jenkins artifacts.
- GoLang: the console shows passing tests and 56.7% total statement coverage. HTML and raw coverage files are archived. The 100% value for the routes package is not the overall coverage.

### Dependency Checking

- Python: pip-audit reports 45 known vulnerabilities in six packages and produces a JSON report.
- Java: Dependency-Check reports vulnerable dependencies and produces an HTML report.
- GoLang: govulncheck reports four vulnerabilities affecting the code from two modules, plus additional findings in imported packages and required modules.

The captured dependency jobs finish successfully while preserving vulnerability findings in their reports. Successful execution and report archiving do not mean that vulnerabilities were resolved. The student reports that the instructor permitted leaving some dependency issues unresolved for this exercise.

### Reports and Artifact Management

Reports are archived and accessible through Jenkins build pages using the artifact and view/download links. The screenshots establish Jenkins-managed artifact access; they do not independently establish the physical local or remote storage backend.

| Check | Archived reports shown |
| --- | --- |
| Credential scans | `gitleaks-report.json` |
| Python unit tests | `test-results.xml`, `coverage.xml`, `htmlcov/` |
| Java unit tests | Surefire XML and text reports |
| GoLang unit tests | `coverage.html`, `coverage.out` |
| Python dependencies | `pip-audit.json` |
| Java dependencies | `dependency-check-report.html` |
| GoLang dependencies | `govulncheck-report.txt` |

### Failure Notifications

The `notification-test` Freestyle job is intentionally configured to fail. The evidence shows an email and a Slack notification for its build 19, both indicating continued failure. This demonstrates delivery through both channels for the demo job; it does not establish notification configuration on every CI job.

## Screenshot Evidence

Screenshots are linked rather than embedded. Each description is based on inspection of the image contents.

| Step | Screenshot | Evidence |
| --- | --- | --- |
| 1 | [Python credential scan](screenshots/01-python-credential-scan-console.png) | Attendance API checkout, Gitleaks execution, no leaks reported, artifact archiving, and successful build. |
| 2 | [Python credential report](screenshots/02-python-credential-scan-artifacts.png) | Archived Gitleaks JSON report is accessible in Jenkins. |
| 3 | [Python unit tests](screenshots/03-python-unit-test-console.png) | 21 passed tests, one deselected test, coverage generation, and recorded test results. |
| 4 | [Python test artifacts](screenshots/04-python-unit-test-artifacts.png) | HTML coverage directory, coverage XML, and test-result XML archived for build 4. |
| 5 | [Python dependency scan](screenshots/05-python-dependency-check-console.png) | Checkout from the student's attendance repository, pip-audit findings, JSON report generation, and successful completion. |
| 6 | [Python dependency report](screenshots/06-python-dependency-check-artifacts.png) | Archived pip-audit JSON report. |
| 7 | [GoLang credential scan](screenshots/07-golang-credential-scan-console.png) | Employee API checkout, Gitleaks execution, no leaks reported, and successful build. |
| 8 | [GoLang credential report](screenshots/08-golang-credential-scan-artifacts.png) | Archived Gitleaks JSON report is accessible in Jenkins. |
| 9 | [GoLang unit tests](screenshots/09-golang-unit-test-console.png) | Passing tests, 56.7% total statement coverage, and successful completion. |
| 10 | [GoLang coverage artifacts](screenshots/10-golang-unit-test-artifacts.png) | Employee API source reference and archived HTML/raw coverage reports. |
| 11 | [GoLang dependency scan](screenshots/11-golang-dependency-check-console.png) | Vulnerability summary and successful completion with findings present. |
| 12 | [GoLang dependency report](screenshots/12-golang-dependency-check-artifacts.png) | Employee API source reference and archived govulncheck text report. |
| 13 | [Java credential scan](screenshots/13-java-credential-scan-console.png) | Spring3Hibernate checkout and three Gitleaks findings, followed by archiving and successful completion. |
| 14 | [Java credential report](screenshots/14-java-credential-scan-artifacts.png) | Archived JSON report from the Java credential scan. |
| 15 | [Java unit tests](screenshots/15-java-unit-test-console.png) | Build 7: three passing tests, JaCoCo report generation, and successful completion. |
| 16 | [Java test artifacts](screenshots/16-java-unit-test-artifacts.png) | Build 8: archived Surefire XML and text reports. This is a different build from step 15. |
| 17 | [Java dependency scan](screenshots/17-java-dependency-check-console.png) | Vulnerability findings, scan completion, and artifact archiving. |
| 18 | [Java dependency report](screenshots/18-java-dependency-check-artifacts.png) | Archived Dependency-Check HTML report. |
| 19 | [Failure notifications](screenshots/19-failure-notifications-email-slack.png) | Email and Slack delivery for the deliberately failing notification demo, including build 19. |

## Implementation Notes

- The Python dependency screenshot uses `Happyrana567/attendance-api`, branch `fix/jenkins-unit-test`, rather than directly checking out the assignment's upstream repository. The captured commit message describes a PostgreSQL client initialization fix for unit tests.
- Java test execution and test artifact screenshots show different builds; they are documented separately.
- Java coverage generation is visible, but an archived or opened Java coverage report is not shown: **No screenshot captured**.
- Separate coverage jobs are not shown; coverage runs within the unit-test jobs.
- Physical artifact-storage configuration and notification settings for individual CI jobs: **No screenshot captured**.

## How to Run

Use the existing configured Jenkins instance and its installed check tools:

1. Open the desired language's credential-scan, unit-test, or dependency-check job.
2. Select **Build Now**.
3. Open the build's **Console Output** to inspect the check results, including findings and test counts.
4. Open **Build Artifacts** or **Last Successful Artifacts** to view or download the archived reports. For published test results, use **Tests**.
5. Run the dedicated `notification-test` job to reproduce the intentional failure and check the configured email inbox and Slack channel.

This directory contains documentation and screenshot evidence, not exported Jenkins job configurations or a standalone provisioning script.
