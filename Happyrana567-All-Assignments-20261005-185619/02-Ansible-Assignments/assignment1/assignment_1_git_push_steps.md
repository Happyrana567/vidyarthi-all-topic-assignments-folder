# Assignment 1: Steps to Push the README to GitHub

This document records the steps used to successfully push the Assignment 1 README to the personal branch in the Ansible repository.

## Goal

Push the current Assignment 1 README from the local Ansible control node to:

- Repository: `OT-MyGurukulam/Ansible_35`
- Branch: `Happyrana567`
- File: `assignment1/assignment_1_readme.md`

> Important: This assignment is performed with Ansible ad-hoc commands. No Ansible playbook (`.yml`) and no shell-wrapper script were included in the final assignment submission.

## Local paths

The current README was created outside the cloned repository at:

```text
/home/happy123/devops/ansible/assignment1/assignment_1_readme.md
```

The actual local clone of the Ansible GitHub repository was:

```text
/home/happy123/devops/ansible/Ansible_35
```

The README had to be copied into the repository before it could be committed and pushed:

```text
/home/happy123/devops/ansible/Ansible_35/assignment1/assignment_1_readme.md
```

## 1. Enter the correct repository

```bash
cd /home/happy123/devops/ansible/Ansible_35
```

Always confirm that you are in the correct repository before working with Git:

```bash
pwd
git rev-parse --show-toplevel
git remote -v
git branch --show-current
```

Expected details:

```text
Repository root: /home/happy123/devops/ansible/Ansible_35
Remote: git@github.com:OT-MyGurukulam/Ansible_35.git
Branch: Happyrana567
```

## 2. Check the branch status

```bash
git status --short
git log -1 --oneline
git ls-tree -r --name-only HEAD -- assignment1
```

This verifies the current branch, the most recent commit, and the Assignment 1 files currently tracked by Git.

## 3. Copy the latest README

Copy the current README from the local Ansible working folder into the actual `Ansible_35` repository:

```bash
cp /home/happy123/devops/ansible/assignment1/assignment_1_readme.md \
   assignment1/assignment_1_readme.md
```

Check that it is present:

```bash
ls -lah assignment1/
```

## 4. Remove the old playbook

The old `user_project_management.yml` file was a playbook and was not required for this ad-hoc-command assignment. Remove it from Git tracking:

```bash
git rm -f assignment1/user_project_management.yml
```

If the file was already deleted locally, use this instead to stage the deletion:

```bash
git add -u -- assignment1
```

## 5. Stage only the intended README changes

Stage the new README explicitly:

```bash
git add assignment1/assignment_1_readme.md
```

Do not stage unrelated files such as:

```text
execute_assignment.sh
ansible.cfg
```

Confirm exactly what will be committed:

```bash
git status --short
git diff --cached --name-status
```

Expected staged result:

```text
A  assignment1/assignment_1_readme.md
D  assignment1/user_project_management.yml
```

## 6. Commit the changes

Create a meaningful commit:

```bash
git commit -m "docs: add assignment 1 ad-hoc command README"
```

Confirm the commit:

```bash
git log -1 --oneline
```

## 7. Handle a rejected push safely

If `git push` is rejected with a `fetch first` or non-fast-forward error, do not use `git push --force`.

Fetch and merge the latest remote branch first:

```bash
git fetch origin
git pull --no-rebase origin Happyrana567
```

If Git opens the Nano editor for a merge commit message:

1. Press `Ctrl + O`
2. Press `Enter`
3. Press `Ctrl + X`

If Git reports a conflict, stop and inspect it:

```bash
git status
```

Resolve only the listed conflict files, then continue with the merge.

## 8. Push to GitHub

Once the branch is integrated with the remote branch, push normally:

```bash
git push origin Happyrana567
```

A successful push displays output similar to:

```text
To github.com:OT-MyGurukulam/Ansible_35.git
   <old-commit>..<new-commit>  Happyrana567 -> Happyrana567
```

## 9. Verify on GitHub

Open the GitHub repository and select branch `Happyrana567`:

```text
OT-MyGurukulam / Ansible_35 / Happyrana567
```

Then open:

```text
assignment1/assignment_1_readme.md
```

The expected Assignment 1 directory contains the README, and the old playbook should not be present:

```text
assignment1/
└── assignment_1_readme.md
```

## Final checklist

- [x] Used the correct repository: `Ansible_35`
- [x] Used the personal branch: `Happyrana567`
- [x] Copied the latest local README into the repository clone
- [x] Staged only the README and deletion of the old playbook
- [x] Avoided adding `execute_assignment.sh`
- [x] Did not use a playbook for the ad-hoc-command assignment
- [x] Pulled remote updates before retrying a rejected push
- [x] Verified `assignment_1_readme.md` in GitHub
