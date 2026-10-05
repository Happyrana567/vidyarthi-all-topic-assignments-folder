## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 7 — Maven Build Utility

## Objective

Create a Bash utility named `buildMaven.sh` to manage build operations of a Maven-based Java project.

The utility provides command-line options to:

- Generate the project artifact
- Install the artifact into the local Maven repository
- Perform static code analysis using Checkstyle, FindBugs, or PMD
- Perform unit test and code coverage analysis
- Deploy the artifact to a Tomcat web server
- Display command-line help

## Repository

The Maven project used for this assignment is:

```text
https://github.com/opstree/spring3hibernate.git
```

The project is a Maven-based Java web application packaged as a WAR.

---

# Environment

| Component | Version / Details |
|---|---|
| Operating System | Ubuntu Linux |
| Java | 11.0.31 |
| Maven | 3.6.3 |
| Tomcat | 9 |
| Packaging | WAR |
| Group ID | `Spring3HibernateApp` |
| Artifact ID | `Spring3HibernateApp` |
| Version | `1.8-SNAPSHOT` |

Generated artifact:

```text
spring3hibernate/target/Spring3HibernateApp.war
```

---

# Utility Interface

The `buildMaven.sh` utility supports the following command-line flags:

| Flag | Operation |
|---|---|
| `-a` | Generate the project artifact |
| `-i` | Install the artifact to the local Maven repository |
| `-s <tool>` | Perform static code analysis |
| `-t <plugin>` | Perform unit testing and code coverage |
| `-d` | Deploy the artifact to Tomcat |
| `-h` | Display help |

Supported static analysis tools:

```text
checkstyle
findbugs
pmd
```

For the unit-test and code-coverage operation, Cobertura was used.

---

# Mandatory Requirements

## 1. Command-Line Help

### What this step does

The `-h` option displays the usage information, supported flags, static-analysis tools, and command examples provided by `buildMaven.sh`.

### Command used

```bash
./buildMaven.sh -h
```

### Verification

The help output displayed all supported options:

```text
-a
-i
-s <tool>
-t <plugin>
-d
-h
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-01-help.png`

![Assignment 7 — Help Verification](screenshots/part-a-step-01-help.png)

### Result

The command-line help is implemented and correctly displays the available utility operations.

---

## 2. Generate the Project Artifact

### What this step does

The `-a` option generates the Maven project artifact using the Maven build process.

### Command used during implementation

```bash
./buildMaven.sh -a
```

### Verification

The existing generated artifact was verified without rebuilding the project:

```bash
ls -lh spring3hibernate/target/Spring3HibernateApp.war
file spring3hibernate/target/Spring3HibernateApp.war
```

The verified artifact was:

```text
spring3hibernate/target/Spring3HibernateApp.war
```

The WAR file was approximately 21 MB and was identified as a valid archive.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-artifact.png`

![Assignment 7 — Artifact Verification](screenshots/part-a-step-02-artifact.png)

### Result

The Maven WAR artifact was successfully generated and is present in the project's `target` directory.

---

## 3. Install the Artifact to the Local Maven Repository

### What this step does

The `-i` option installs the generated Maven artifact into the user's local Maven repository.

### Command used during implementation

```bash
./buildMaven.sh -i
```

The utility uses:

```bash
mvn install -Ddependency-check.skip=true
```

The dependency-check plugin attempted external vulnerability-data downloads during installation. Skipping that plugin allowed the artifact installation to complete successfully.

### Verification

The local Maven repository was verified at:

```text
~/.m2/repository/Spring3HibernateApp/Spring3HibernateApp/1.8-SNAPSHOT/
```

The installed WAR artifact was verified as:

```text
Spring3HibernateApp-1.8-SNAPSHOT.war
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-03-local-repo.png`

![Assignment 7 — Local Maven Repository Verification](screenshots/part-a-step-03-local-repo.png)

### Result

The generated WAR artifact was successfully installed into the local Maven repository.

---

## 4. Checkstyle Static Code Analysis

### What this step does

The `-s` option accepts a static-analysis tool as an argument. With `checkstyle`, the utility performs Checkstyle analysis on the Maven project.

### Command used during implementation

```bash
./buildMaven.sh -s checkstyle
```

The underlying Maven operation is:

```bash
mvn checkstyle:checkstyle
```

### Verification

The generated Checkstyle reports were verified:

```text
spring3hibernate/target/checkstyle-result.xml
spring3hibernate/target/site/checkstyle.html
spring3hibernate/target/site/checkstyle.rss
```

The completed execution reported 813 Checkstyle violations. The build was not configured to fail on the number of violations because threshold-based failure is an optional requirement.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-04-checkstyle.png`

![Assignment 7 — Checkstyle Verification](screenshots/part-a-step-04-checkstyle.png)

### Result

Checkstyle analysis was successfully performed and its reports were generated.

---

## 5. FindBugs Static Code Analysis

### What this step does

The `-s findbugs` option performs FindBugs static code analysis on the Maven project.

### Command used during implementation

```bash
./buildMaven.sh -s findbugs
```

The underlying Maven operation is:

```bash
mvn findbugs:findbugs
```

### Verification

The generated FindBugs reports were verified:

```text
spring3hibernate/target/findbugs.xml
spring3hibernate/target/findbugs/findbugsXml.xml
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-05-findbugs.png`

![Assignment 7 — FindBugs Verification](screenshots/part-a-step-05-findbugs.png)

### Result

FindBugs analysis completed successfully and generated its analysis output.

---

## 6. PMD Static Code Analysis

### What this step does

The `-s pmd` option performs PMD static code analysis on the Maven project.

### Command used during implementation

```bash
./buildMaven.sh -s pmd
```

The underlying Maven operation is:

```bash
mvn pmd:pmd
```

### Verification

The generated PMD reports were verified:

```text
spring3hibernate/target/pmd.xml
spring3hibernate/target/pmd/rulesets/001-maven-pmd-plugin-default.xml
spring3hibernate/target/reports/pmd.html
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-06-pmd.png`

![Assignment 7 — PMD Verification](screenshots/part-a-step-06-pmd.png)

### Result

PMD analysis completed successfully and generated its analysis output.

---

## 7. Unit Tests and Code Coverage

### What this step does

The `-t` option performs unit-test analysis and code coverage using the supplied plugin name.

For this project, Cobertura was used.

### Command used during implementation

```bash
./buildMaven.sh -t cobertura
```

The underlying Maven operation is:

```bash
mvn test cobertura:cobertura
```

### Verification

The Surefire test reports showed:

```text
EmployeeBeanTest
Tests: 1
Failures: 0
Errors: 0
Skipped: 0

EmployeeServiceImplTest
Tests: 2
Failures: 0
Errors: 0
Skipped: 0
```

Overall:

```text
Tests run: 3
Failures: 0
Errors: 0
Skipped: 0
```

Cobertura output was also verified:

```text
spring3hibernate/target/cobertura/cobertura.ser
spring3hibernate/target/generated-classes/cobertura/cobertura.properties
spring3hibernate/target/site/cobertura/coverage.xml
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-07-tests-coverage.png`

![Assignment 7 — Unit Tests and Coverage Verification](screenshots/part-a-step-07-tests-coverage.png)

### Result

All 3 unit tests completed successfully with zero failures and zero errors, and Cobertura coverage output was generated successfully.

---

## 8. Deploy the Artifact to Tomcat

### What this step does

The `-d` option deploys the generated WAR artifact to the Tomcat web server.

### Command used during implementation

```bash
./buildMaven.sh -d
```

The configured Tomcat deployment directory is:

```text
/var/lib/tomcat9/webapps/
```

### Verification

The deployed WAR and exploded application directory were verified:

```text
/var/lib/tomcat9/webapps/Spring3HibernateApp.war
/var/lib/tomcat9/webapps/Spring3HibernateApp/
```

The application endpoint was also checked:

```bash
curl -I http://localhost:8080/Spring3HibernateApp/
```

The response was:

```text
HTTP/1.1 405
Allow: GET
```

The `405` response is expected for this particular verification because `curl -I` sends a `HEAD` request while the application endpoint allows `GET`. The response confirms that the deployed application is responding.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-08-tomcat.png`

![Assignment 7 — Tomcat Deployment Verification](screenshots/part-a-step-08-tomcat.png)

### Result

The WAR artifact was successfully deployed to Tomcat, the application was exploded under the Tomcat `webapps` directory, and the application endpoint responded to the HTTP request.

---

# Optional Requirements

The following optional requirements were not implemented because they were not mandatory:

- Generate application documentation
- Configure Checkstyle threshold-based build failure
- Configure FindBugs threshold-based build failure
- Configure PMD threshold-based build failure
- Configure code-coverage threshold-based build failure

The absence of threshold-based failure does not prevent the mandatory static-analysis and coverage operations from completing successfully.

---

# Final Verification

The Assignment 7 repository was checked after the completed implementation.

### Git branch

```text
Happyrana567
```

### Remote status

The branch was up to date with:

```text
origin/Happyrana567
```

### Current repository state

The Git status showed an unrelated modification under:

```text
../../ansible/Ansible_35
```

This unrelated work was deliberately left untouched and was not staged as part of Assignment 7.

### Latest existing commit at the start of documentation

```text
2ffb92e Complete Assignment 8 documentation and verification
```

### 📸 Final Verification Screenshot

**Image path:** `screenshots/final-01-git-verification.png`

![Assignment 7 — Final Git Verification](screenshots/final-01-git-verification.png)

---

# Repository Structure

The relevant Assignment 7 structure is:

```text
assignment7.0/
├── README.md
├── buildMaven.sh
├── screenshots/
│   ├── part-a-step-01-help.png
│   ├── part-a-step-02-artifact.png
│   ├── part-a-step-03-local-repo.png
│   ├── part-a-step-04-checkstyle.png
│   ├── part-a-step-05-findbugs.png
│   ├── part-a-step-06-pmd.png
│   ├── part-a-step-07-tests-coverage.png
│   ├── part-a-step-08-tomcat.png
│   └── final-01-git-verification.png
└── spring3hibernate/
    ├── pom.xml
    ├── src/
    └── ...
```

---

# Assignment 7 Result

All mandatory requirements were successfully implemented and verified:

- [x] Generate project artifact
- [x] Install artifact to local Maven repository
- [x] Perform Checkstyle analysis
- [x] Perform FindBugs analysis
- [x] Perform PMD analysis
- [x] Perform unit tests
- [x] Perform code coverage analysis
- [x] Deploy artifact to Tomcat
- [x] Provide command-line help

The optional requirements were not implemented, as permitted by the assignment.

**Assignment 7 — Completed Successfully.** ✅
