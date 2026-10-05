# Jenkins Assignment-02: Authentication and Authorization


## Assignment Question

```text
Assignment -02

Topics Covered: (User Authentication, User Authorization)

Part 1
There is an organization which has 3 teams based on user roles :

- Developer
- DevOps
- Testing

First, you need to create 9 Jenkins jobs. Each job will print its job name, and build number.

For the Developer, create 3 dummy jobs, visible in the developer view

job1:- dev-1
job2:- dev-2
job3:- dev-3

For Testing, create 3 dummy jobs, visible in the testing view

job1:- test-1
job2:- test-2
job3:- test-3

For DevOps, create 3 dummy jobs, visible in the devops view

job1:- devops-1
job2:- devops-2
job3:- devops-3

Users in each team:

developer: [ They can see only dev jobs, can build it, see workspace and configure it ]
  - developer-1
  - developer-2
testing: [ They can see all test jobs, can build it, see workspace and can configure it, | They can also view dev jobs ]
  - testing-1
  - testing-2
devops: [ They can see all devops jobs, can build it, see workspace and can configure it, | They can also view dev and test jobs ]
  - devops-1
  - devops-2
Administration
  - admin-1 [ It will have full access ]

See what Authorization strategy suits it and implement it.
Also, go through all authorization strategies.

Legacy mode
Project Based
Matrix Based
Role-Based

Part 2
Enable SSO with Google for admin user
```

## Assignment Overview

This assignment implements a Jenkins instance organized around the Developer, Testing, and DevOps teams. Nine dummy jobs were created and grouped into three corresponding views. Every job is configured to print the Jenkins job name and build number, providing a simple and repeatable build verification.

Authentication and authorization were configured separately. Local Jenkins users represent the team members and administrator, while Role-Based Authorization Strategy is used to apply the required access rules consistently. Google SSO was configured for the administrator as required in Part 2; the configuration was subsequently switched back to **Login with Jenkins' own user database**, removing the Google-login option for the final local-user state shown in the evidence.

## Technologies Used

- Jenkins and Git
- Role-Based Authorization Strategy
- Google OAuth / Google Login
- Jenkins local user database

## Assignment Structure

```text
assignment2/
|-- README.md
`-- screenshots/
    `-- 12 evidence images (steps 01-10, 11A, and 11B)
```

## Features Implemented

### Jenkins Jobs and Views

| Team / View | Jobs |
| --- | --- |
| Developer view | `dev-1`, `dev-2`, `dev-3` |
| Testing view | `test-1`, `test-2`, `test-3` |
| DevOps view | `devops-1`, `devops-2`, `devops-3` |

Each dummy job prints the following Jenkins environment values during a build:

```text
Job Name: $JOB_NAME
Build Number: $BUILD_NUMBER
```

### Users, Roles, and Access Model

| Role | Users | Own-team access | Cross-team access |
| --- | --- | --- | --- |
| Developer | `developer-1`, `developer-2` | View, build, view workspace, and configure `dev-*` jobs | No access to Testing or DevOps jobs |
| Testing | `testing-1`, `testing-2` | View, build, view workspace, and configure `test-*` jobs | Read-only visibility of `dev-*` jobs |
| DevOps | `devops-1`, `devops-2` | View, build, view workspace, and configure `devops-*` jobs | Read-only visibility of `dev-*` and `test-*` jobs |
| Administrator | `admin-1` | Full Jenkins administration and job access | Full access |

The job-name patterns `dev-*`, `test-*`, and `devops-*` make the permissions easy to maintain. Permissions are assigned to roles rather than copied individually to each user; team members inherit the appropriate role. This implements least privilege while still meeting the required one-way visibility between teams.

## Implementation and Evidence

The screenshots below are stored in the repository's `screenshots/` directory. The first ten evidence items use one image each; Step 11 contains two related images to document the return from Google SSO to local Jenkins authentication.

1. **Verified the nine assignment jobs:** Confirmed that Jenkins contains the required `dev-1` to `dev-3`, `test-1` to `test-3`, and `devops-1` to `devops-3` jobs. Each dummy job is configured to print its job name and build number.

   [All required Jenkins jobs](screenshots/Screenshot_01_All_Jobs.png)

2. **Verified the Developer view:** Confirmed that the Developer view contains only `dev-1`, `dev-2`, and `dev-3`.

   [Developer view showing dev jobs](screenshots/Screenshot_02_Developer_view.png)

3. **Verified the Testing view:** Confirmed that Testing can view the `test-*` jobs as well as the required read-only Developer jobs.

   [Testing view showing test and dev jobs](screenshots/Screenshot_03_Testing_view.png)

4. **Verified the DevOps view:** Confirmed that DevOps can view the `devops-*`, `test-*`, and `dev-*` jobs.

   [DevOps view showing DevOps, Testing, and Developer jobs](screenshots/Screenshot_04_Devops_view.png)

5. **Verified Developer access:** Signed in as `developer-1` and opened `dev-1`. The visible **Build Now**, **Workspace**, and **Configure** actions demonstrate the required management access to a Developer job.

   [Developer-1 access to dev-1](screenshots/Screenshot_05_Developer_Access_developer-1.png)

6. **Verified Testing access:** Signed in as `testing-1` and opened `test-1`. The visible **Build Now**, **Workspace**, and **Configure** actions demonstrate the required management access to a Testing job.

   [Testing-1 access to test-1](screenshots/Screenshot_06_Testing_Access_testing-1.png.png)

7. **Verified DevOps access:** Signed in as `devops-1` and opened `devops-1`. The visible **Build Now**, **Workspace**, and **Configure** actions demonstrate the required management access to a DevOps job.

   [DevOps-1 access to devops-1](screenshots/Screenshot_07_DevOps_Access_devops-1.png.png)

8. **Configured role definitions and item permissions:** Created global and item roles for the teams, using job-name patterns for Developer, Testing, and DevOps access. The screen shows the corresponding permission configuration.

   [Global roles and item role configuration](screenshots/Screenshot_08_Global_roles_management.png)

9. **Created the Google OAuth client:** Created the Google OAuth client for Jenkins and configured the authorized redirect URI used by the Jenkins Google-login flow.

   [Google OAuth client configuration](screenshots/Screenshot_09_Google_OAuth_Client.png)

10. **Configured Google SSO in Jenkins:** Set the Jenkins Security Realm to **Login with Google** and selected **Role-Based Strategy** for authorization.

    [Jenkins Google login and Role-Based Strategy configuration](screenshots/Screenshot_10_login_with_google_hai.png)

11. **Returned to Jenkins' own user database:** Switched the Security Realm back to **Jenkins' own user database** while retaining **Role-Based Strategy**. After this change, the previously Google-authenticated account `happyrana567@gmail.com` appears struck through in Role Management, documenting that the Google-authenticated identity is no longer active under the local Jenkins user database.

    **11A — Jenkins' own user database selected**

    [Jenkins own user database selected in Security Realm](screenshots/Screenshot_11A_signin_back_to_jenkins_user_own_database.png)

    **11B — Google-authenticated account struck through in Role Management**

    [Role Management after switching to local Jenkins user database](screenshots/Screenshot_11B_manage_role_par_emailid_ke_uppar_line_hai.png)

## Authorization Strategy Review

### Legacy Mode

Legacy mode is Jenkins' historical compatibility authorization behavior. Its principal advantage is simplicity for an older or already-established Jenkins environment: it can preserve familiar behavior and reduce migration effort where older plugins or configurations depend on it. Its main weakness is that it is not a strong choice for a new multi-team setup. It does not provide the clear, scalable, least-privilege structure needed to express different job permissions for Developers, Testers, and DevOps engineers. It is therefore better treated as a compatibility option than as a governance model for this assignment.

### Project-Based Matrix Authorization

Project-Based Matrix Authorization allows permissions to be defined at individual job or folder scope, in addition to broader Jenkins permissions. Its strength is precision: a team can be allowed to configure one sensitive deployment job while being denied access to another, and exceptions can be granted without changing every other project. This is useful where projects have genuinely different security boundaries. The trade-off is administrative overhead. With nine jobs and several groups, maintaining repeated per-project rules can become error-prone, difficult to audit, and prone to permission drift as jobs are added or renamed. It is appropriate for special-case projects, but unnecessarily granular as the primary model for the team patterns in this assignment.

### Matrix-Based Security

Matrix-Based Security presents a permissions matrix that maps users or groups directly to Jenkins capabilities such as read, build, configure, workspace access, and administration. It is built into many Jenkins setups and makes the allowed actions explicit, which is useful for small instances or a limited number of exceptional users. However, direct user-to-permission assignments scale poorly. Every new employee or job can require multiple manual edits, and it becomes harder to see the business meaning behind a collection of individual permission cells. A matrix can represent this assignment correctly, but it is more cumbersome than necessary when two users share each team role and access should be consistent.

### Role-Based Authorization

Role-Based Authorization Strategy (commonly provided by the Role-based Authorization Strategy plugin) groups permissions into named global and item roles, then assigns users to those roles. Its advantages are clarity, reuse, and scalability. A `developer` role can be limited to `dev-*` jobs, while `testing` and `devops` roles can receive both their own-team management permissions and intentional read-only visibility to upstream work. Adding another team member is then a single role assignment, rather than a sequence of per-job permission changes. Pattern-based item roles also keep the policy aligned with the job naming convention and make reviews easier.

The principal drawback is configuration discipline: role patterns and permissions must be designed carefully, and overlapping roles can accidentally grant more access than intended. It also adds a plugin dependency and administrators must understand the distinction between global permissions and item-level permissions. Those costs are manageable here because the team boundaries and job prefixes are clear.

### Why Role-Based Authorization Is the Best Fit

Role-Based Authorization is the most suitable strategy for this organization because access is defined by **team membership**, not by a series of unrelated exceptions. The Developer, Testing, DevOps, and Administrator responsibilities map directly to named roles. Item patterns keep job visibility and management privileges aligned with the three job families, while the controlled read-only cross-team access reflects the assignment without granting build or configuration rights beyond a user's own team. This gives the organization a maintainable least-privilege model that is easy to extend when new users or jobs are introduced.

## How to Run

Use the existing configured Jenkins instance:

1. Open the Developer, Testing, or DevOps view and run a corresponding dummy job.
2. Inspect **Console Output** for the job name and build number.
3. Sign in with the relevant team account to check its permitted jobs and actions against the access table.
4. Review the role definitions and assignments with the administrator account.
5. For Google SSO, refer to the configuration evidence below the access table. The documented final state uses Jenkins' own user database, so Google login is not the active final login method.

## Security Notes

- Authentication confirms who a user is; authorization determines what that user is allowed to do after signing in.
- Keep Google OAuth client secrets and Jenkins credentials out of this repository. Store them only in Jenkins' credential/configuration management.
- After changing a Jenkins security realm or authorization strategy, verify access with non-administrator test accounts before ending the administrator session.
- Review role mappings whenever a user joins, changes teams, or leaves the organization.

---
