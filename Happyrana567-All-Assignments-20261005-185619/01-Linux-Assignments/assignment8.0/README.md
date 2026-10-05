## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 8 — Git Branch, Tag, and Commit Report Automation

This assignment demonstrates practical Git workflows and three Bash utilities. The working branch is **`Happyrana567`** (master-equivalent) and the feature branch is **`ninja`**.

> **Documentation note:** This assignment was completed previously. The commands below document the original implementation. The screenshots are **post-execution verification evidence**. No branches, tags, files, or other assignment resources are recreated or deleted merely for documentation.

## Contents

- [Part A — Branch, Merge Conflict Resolution and Rebase](#part-a--branch-merge-conflict-resolution-and-rebase)
- [Part B — Branch Management Script](#part-b--branch-management-script)
- [Part C — Tag Management Script](#part-c--tag-management-script)
- [Part D — Commit Report Script](#part-d--commit-report-script)
- [Final Verification](#final-verification)
- [Repository Structure](#repository-structure)

---

# Part A — Branch, Merge Conflict Resolution and Rebase

## A1. Create and Switch to the `ninja` Branch

**What this step does:** Creates the feature branch `ninja` from `Happyrana567` and switches to it.

**Command used during implementation:**

```bash
git switch Happyrana567
git switch -c ninja
```

**Verification:**

```bash
git branch --list ninja
git branch --show-current
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-01-ninja-branch.png`

![Part A — Ninja Branch Verification](screenshots/part-a-step-01-ninja-branch.png)

**Result:** The `ninja` feature branch exists and is the branch used for the feature work.

---

## A2. Create `ninja/README.md`

**What this step does:** Creates the `ninja` directory and its README file containing the initial merge-test content.

**Command used during implementation:**

```bash
mkdir ninja
printf '%s\n' 'Initial ninja branch content' > ninja/README.md
```

**Verification:**

```bash
ls -l ninja/README.md
cat ninja/README.md
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-02-ninja-readme.png`

![Part A — Ninja README Verification](screenshots/part-a-step-02-ninja-readme.png)

**Result:** `ninja/README.md` exists in the completed repository.

---

## A3. Check Status and Commit the Feature Work

**What this step does:** `git status` checks the working tree; `git add` stages the file; `git commit` permanently records the change in Git history.

**Command used during implementation:**

```bash
git status
git add ninja/README.md
git commit -m "Add ninja README"
```

**Verification:**

```bash
git log --oneline --decorate --all
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-03-commit.png`

![Part A — Commit Verification](screenshots/part-a-step-03-commit.png)

**Result:** The original feature work is present in Git history.

---

## A4. Merge `ninja` into `Happyrana567` with a Merge Commit

**What this step does:** Merges the feature branch into the master-equivalent branch. `--no-ff` forces Git to create a dedicated merge commit.

**Command used during implementation:**

```bash
git switch Happyrana567
git merge --no-ff ninja -m "Merge ninja branch into Happyrana567"
```

**Verification:**

```bash
git log --oneline --decorate --graph refs/heads/Happyrana567 refs/heads/ninja -20
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-04-merge.png`

![Part A — Merge Verification](screenshots/part-a-step-04-merge.png)

**Result:** Git history contains `60ab088 Merge ninja branch into Happyrana567`.

---

## A5. Make Divergent Changes on Both Branches

**What this step does:** Changes the same file independently on both branches so Git has two competing versions during the next merge.

**Commands used during implementation:**

On `Happyrana567`:

```bash
printf '%s\n' 'Happyrana567 version' > ninja/README.md
git add ninja/README.md
git commit -m "Update README in master branch"
```

On `ninja`:

```bash
git switch ninja
printf '%s\n' 'ninja version' > ninja/README.md
git add ninja/README.md
git commit -m "Update README in ninja branch"
```

**Verification:**

```bash
git log --oneline --decorate --graph refs/heads/Happyrana567 refs/heads/ninja -20
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-05-divergent-changes.png`

![Part A — Divergent Changes](screenshots/part-a-step-05-divergent-changes.png)

**Result:** The history contains separate commits `f151983` and `8ba3157` for the two branch changes.

---

## A6. Generate and Resolve the Merge Conflict Using `theirs`

**What this step does:** Merges `ninja` into `Happyrana567`. Because both branches changed the same file, Git generates a conflict. While on `Happyrana567`, `ours` means `Happyrana567` and `theirs` means `ninja`.

**Commands used during implementation:**

```bash
git switch Happyrana567
git merge ninja

git checkout --theirs ninja/README.md
git add ninja/README.md
git commit -m "Resolve merge conflict using theirs"
```

**Verification:**

```bash
git show --stat --oneline 31d07d9
git show 31d07d9:'linux_maven_github_assignments/assignment8.0/ninja/README.md'
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-06-conflict-resolution.png`

![Part A — Conflict Resolution](screenshots/part-a-step-06-conflict-resolution.png)

**Result:** Commit `31d07d9` resolves the conflict and the final file content is `Changes in ninja branch`, proving the `ninja`/`theirs` version was retained.

---

## A7. Simulate the Workflow Using Rebase

**What this step does:** Replays commits from a temporary feature branch onto a different base branch, demonstrating a linear-history workflow.

**Commands used during implementation:**

```bash
git switch Happyrana567
git switch -c rebase-base
printf '%s\n' 'Base branch change' > rebase-base.txt
git add rebase-base.txt
git commit -m "Add base branch change"

git switch -c rebase-demo
printf '%s\n' 'Demo branch change' > rebase-demo.txt
git add rebase-demo.txt
git commit -m "Add demo branch change"

git rebase rebase-base
```

The same pattern was also performed with `rebase-test-base` and `rebase-test`.

**Verification:**

```bash
git reflog --all --date=short | grep -E 'rebase|rebase-base|rebase-demo|rebase-test'
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-a-step-07-rebase.png`

![Part A — Rebase Verification](screenshots/part-a-step-07-rebase.png)

**Result:** Reflog records show `rebase (start)`, `rebase (pick)`, and `rebase (finish)` for the completed simulations.

---

# Part B — Branch Management Script

`gitBranches.sh` automates listing, creation, deletion, merging, and rebasing of branches.

Implementation commit:

```text
6d9d40b Add Git branch management script
```

## B1. List Branches

**What this does:** Lists local Git branches.

**Command used during implementation:**

```bash
./gitBranches.sh -l
```

**Verification:**

```bash
./gitBranches.sh -l
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-01-list.png`

![Part B — List Branches](screenshots/part-b-step-01-list.png)

**Result:** The completed script lists the assignment branches, including `Happyrana567` and `ninja`.

---

## B2. Create a Branch

**What this does:** Uses `git switch -c` to create and immediately switch to a new branch.

**Command used during implementation:**

```bash
./gitBranches.sh -b <branch_name>
```

**Verification:** The existing branch state is inspected; no new branch is created merely for documentation.

```bash
git branch --list
git branch --show-current
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-02-create.png`

![Part B — Create Branch Verification](screenshots/part-b-step-02-create.png)

**Result:** The script's branch-creation functionality was previously exercised and the repository retains the required assignment branches.

---

## B3. Delete a Branch

**What this does:** Uses `git branch -d` to delete a fully merged branch.

**Command used during implementation:**

```bash
./gitBranches.sh -d <branch_name>
```

**Verification:**

```bash
./gitBranches.sh -l
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-03-delete.png`

![Part B — Delete Branch Verification](screenshots/part-b-step-03-delete.png)

**Result:** The previously used temporary/test branch is absent. No existing assignment branch is deleted again for documentation.

---

## B4. Merge Two Branches

**What this does:** Accepts source with `-1` and target with `-2`, switches to the target, and merges the source into it.

**Command used during implementation:**

```bash
./gitBranches.sh -m -1 <branch_name1> -2 <branch_name2>
```

Example:

```bash
./gitBranches.sh -m -1 ninja -2 Happyrana567
```

**Verification:**

```bash
git log --oneline --decorate --graph refs/heads/Happyrana567 refs/heads/ninja -20
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-04-merge.png`

![Part B — Merge Script Verification](screenshots/part-b-step-04-merge.png)

**Result:** Existing Git history confirms the completed merge workflow.

---

## B5. Rebase Two Branches

**What this does:** Switches to the source branch and rebases it onto the target branch.

**Command used during implementation:**

```bash
./gitBranches.sh -r -1 <branch_name1> -2 <branch_name2>
```

Example:

```bash
./gitBranches.sh -r -1 ninja -2 Happyrana567
```

**Verification:**

```bash
git reflog --all --date=short | grep -E 'rebase|rebase-base|rebase-demo|rebase-test'
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-b-step-05-rebase.png`

![Part B — Rebase Script Verification](screenshots/part-b-step-05-rebase.png)

**Result:** Reflog confirms the completed rebase operations.

---

# Part C — Tag Management Script

`gitTags.sh` automates lightweight Git tag creation, listing, and deletion.

Implementation commit:

```text
350ea8b Add Git tag management script
```

Assignment tag:

```text
ninja_1.1
```

## C1. Create a Tag

**What this does:** Creates a lightweight tag on the current commit.

**Command used during implementation:**

```bash
./gitTags.sh -t <tag_name>
```

Examples:

```bash
./gitTags.sh -t ninja_1.0
./gitTags.sh -t ninja_1.1
```

**Verification:**

```bash
git tag --list
git show-ref --tags
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-01-create.png`

![Part C — Create Tag Verification](screenshots/part-c-step-01-create.png)

**Result:** `ninja_1.1` exists and points to the completed implementation commit `6d9d40b`.

---

## C2. List Tags

**What this does:** Displays all local Git tags.

**Command used during implementation:**

```bash
./gitTags.sh -l
```

**Verification:**

```bash
./gitTags.sh -l
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-02-list.png`

![Part C — List Tags](screenshots/part-c-step-02-list.png)

**Result:** The script lists the existing tags.

---

## C3. Delete a Tag

**What this does:** Deletes a local tag.

**Command used during implementation:**

```bash
./gitTags.sh -d <tag_name>
```

Example:

```bash
./gitTags.sh -d ninja_1.0
```

**Verification:**

```bash
git tag --list
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-c-step-03-delete.png`

![Part C — Delete Tag Verification](screenshots/part-c-step-03-delete.png)

**Result:** The previously removed test tag remains absent. The required `ninja_1.1` tag is not deleted for documentation.

---

# Part D — Commit Report Script

`gitCommitReport.sh` generates a CSV commit report for a supplied repository and number of days.

Implementation commit:

```text
8317c7f Add Git commit report script
```

## D1. Accept Repository URL and Days

**What this does:** `-u` supplies the repository URL and `-d` specifies the number of days to scan.

**Command used during implementation:**

```bash
./gitCommitReport.sh -u <repository_url> -d <days>
```

Example:

```bash
./gitCommitReport.sh -u https://github.com/opstree/spring3hibernate.git -d 40
```

**Verification:**

```bash
ls -l gitCommitReport.sh
bash -n gitCommitReport.sh
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-d-step-01-script.png`

![Part D — Script Verification](screenshots/part-d-step-01-script.png)

**Result:** The script exists and passes Bash syntax validation.

---

## D2. Generate the CSV Commit Report

**What this does:** Clones the supplied repository into a temporary directory, collects commits in the requested period, and writes `commit_report.csv`.

**Command used during implementation:**

```bash
./gitCommitReport.sh -u https://github.com/opstree/spring3hibernate.git -d 5000
head -10 commit_report.csv
```

**Report fields:**

```text
Commit ID, Author Name, Author Email, Commit Message, Changed Files, JIRA Valid
```

Changed files are semicolon-separated.

**Verification:**

```bash
head -10 commit_report.csv
```

### 📸 Verification Screenshot

**Image path:** `screenshots/part-d-step-02-report.png`

![Part D — Commit Report Verification](screenshots/part-d-step-02-report.png)

**Result:** The completed implementation generates the required CSV report.

---

## D3. JIRA Validation

**What this does:** Marks a commit `YES` only when its subject begins with the exact pattern `JIRA-<number>:`.

Valid:

```text
JIRA-123: Fix database connection timeout
```

Invalid:

```text
Fix database connection timeout
```

**Validation command used during implementation:**

```bash
grep ',"YES"$' commit_report.csv
```

**Verification:**

```bash
grep ',"YES"$' commit_report.csv
```

If no rows are returned, none of the scanned commits used the required JIRA prefix; this is not a script failure.

### 📸 Verification Screenshot

**Image path:** `screenshots/part-d-step-03-jira.png`

![Part D — JIRA Validation](screenshots/part-d-step-03-jira.png)

**Result:** The commit-report implementation includes the required JIRA validation logic.

---

# Final Verification

## F1. Script Syntax

```bash
bash -n gitBranches.sh
bash -n gitTags.sh
bash -n gitCommitReport.sh
```

### 📸 Screenshot

**Image path:** `screenshots/final-01-scripts.png`

![Final — Script Verification](screenshots/final-01-scripts.png)

---

## F2. Branches and Tags

```bash
git branch --show-current
git branch -a
```

Expected local branches include:

```text
Happyrana567
ninja
```

### 📸 Screenshot

**Image path:** `screenshots/final-02-branches-tags.png`

![Final — Branch and Tag Verification](screenshots/final-02-branches-tags.png)

---

## F3. Git History

```bash
git log --oneline --decorate --graph refs/heads/Happyrana567 refs/heads/ninja -20
```

Important Assignment 8 commits include:

```text
8317c7f Add Git commit report script
350ea8b Add Git tag management script
6d9d40b Add Git branch management script
31d07d9 Resolve merge conflict using theirs
60ab088 Merge ninja branch into Happyrana567
```

### 📸 Screenshot

**Image path:** `screenshots/final-03-git-history.png`

![Final — Complete Git History](screenshots/final-03-git-history.png)

---

## F4. Repository Status

```bash
git status
---

# Repository Structure

```text

insert:

```markdown
The generated `commit_report.csv` is intentionally not kept in version control.

> **Important:** Do not stage unrelated files outside `assignment8.0`, such as the `ansible` directory.

### 📸 Screenshot

**Image path:** `screenshots/final-04-repository-status.png`

![Final — Repository Status](screenshots/final-04-repository-status.png)

linux_maven_github_assignments/
└── assignment8.0/
    ├── README.md
    ├── gitBranches.sh
    ├── gitTags.sh
    ├── gitCommitReport.sh
    ├── ninja/
    │   └── README.md
    └── screenshots/
        ├── part-a-step-01-ninja-branch.png
        ├── part-a-step-02-ninja-readme.png
        ├── part-a-step-03-commit.png
        ├── part-a-step-04-merge.png
        ├── part-a-step-05-divergent-changes.png
        ├── part-a-step-06-conflict-resolution.png
        ├── part-a-step-07-rebase.png
        ├── part-b-step-01-list.png
        ├── part-b-step-02-create.png
        ├── part-b-step-03-delete.png
        ├── part-b-step-04-merge.png
        ├── part-b-step-05-rebase.png
        ├── part-c-step-01-create.png
        ├── part-c-step-02-list.png
        ├── part-c-step-03-delete.png
        ├── part-d-step-01-script.png
        ├── part-d-step-02-report.png
        ├── part-d-step-03-jira.png
        ├── final-01-scripts.png
        ├── final-02-branches-tags.png
        ├── final-03-git-history.png
        ├── final-04-repository-status.png
```

---

# Conclusion

Assignment 8 demonstrates practical Git branching, merge-conflict resolution, `ours` and `theirs` concepts, rebase simulation, Git tag management, and Bash automation for branch and commit reporting.

The **original implementation commands** document what was performed, while the **verification commands and screenshots** document that the completed work still exists and is correct. This provides a clear execution record without recreating or deleting resources merely for documentation.
