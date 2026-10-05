## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Ansible Assignment-1: User and Project Management System

## Assignment Overview
Create a comprehensive user and project management system using **Ansible ad-hoc commands only**.

---

## Environment Setup

### System Architecture
- **Control Node (Master)**: Local Ubuntu Linux machine
- **Managed Node (Slave)**: EC2 instance (`control_node_1` - `100.62.107.171`)
- **Connection**: SSH with key-based authentication

---

## Pre-requisites & Configuration (One-time Setup)

### Step 1: Fix Locale Issues (Avoid UTF-8 Errors)

**Problem**: Ansible requires UTF-8 encoding but system uses ISO8859-1.

**Solution** - Add to `~/.bashrc`:

```bash
echo 'export LANG=C.UTF-8' >> ~/.bashrc
echo 'export LC_ALL=C.UTF-8' >> ~/.bashrc
source ~/.bashrc
```

**Verify**:

```bash
echo $LANG
echo $LC_ALL
# Output: C.UTF-8
```

---

### Step 2: Configure Ansible Inventory Path

**Problem**: Ansible cannot find the inventory file when working from subdirectories.

**Solution** - Edit `ansible.cfg`:

```bash
nano /home/happy123/devops/ansible/ansible.cfg
```

Change:

```ini
inventory = hosts
```

To:

```ini
inventory = /home/happy123/devops/ansible/hosts
```

Set the `ANSIBLE_CONFIG` environment variable:

```bash
echo 'export ANSIBLE_CONFIG=/home/happy123/devops/ansible/ansible.cfg' >> ~/.bashrc
source ~/.bashrc
```

**Verify**:

```bash
echo $ANSIBLE_CONFIG
# Output: /home/happy123/devops/ansible/ansible.cfg
```

---

## Assignment Execution Commands

### Step 1: Install Required Packages

```bash
ansible control_node_1 -b -m apt -a "name=zsh,acl state=present update_cache=yes"
```

Installs:

- `zsh`: Required for DevOps users whose login shell is `/bin/zsh`.
- `acl`: Provides the `setfacl` and `getfacl` utilities used to implement and verify the detailed permission matrix.

---

### Step 2: Create Groups (Team Structure)

```bash
ansible control_node_1 -b -m group -a "name=dev-team state=present"
ansible control_node_1 -b -m group -a "name=devops-team state=present"
ansible control_node_1 -b -m group -a "name=admin-group state=present"
```

**Verify**:

```bash
ansible control_node_1 -b -m shell -a "getent group | grep -E 'dev-team|devops-team|admin-group'"
```

---

### Step 3: Create Users (9 Users Total)

The assignment requires custom UIDs starting from `2000`. The following commands explicitly assign unique sequential UIDs from `2000` through `2008`.

The password value below is a SHA-512 crypt password hash. Replace it with a securely generated hash when using this configuration outside the assignment environment.

```bash
PASSWORD_HASH='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/'
```

#### Development Team Users (Shell: `/bin/bash`)

```bash
ansible control_node_1 -b -m user -a "name=dev1 uid=2000 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/bash state=present"

ansible control_node_1 -b -m user -a "name=dev2 uid=2001 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/bash state=present"

ansible control_node_1 -b -m user -a "name=dev3 uid=2002 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/bash state=present"
```

#### DevOps Team Users (Shell: `/bin/zsh`)

```bash
ansible control_node_1 -b -m user -a "name=devops1 uid=2003 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/zsh state=present"

ansible control_node_1 -b -m user -a "name=devops2 uid=2004 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/zsh state=present"

ansible control_node_1 -b -m user -a "name=devops3 uid=2005 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/zsh state=present"
```

#### Admin Group Users (Shell: `/bin/sh`)

```bash
ansible control_node_1 -b -m user -a "name=admin1 uid=2006 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/sh state=present"

ansible control_node_1 -b -m user -a "name=admin2 uid=2007 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/sh state=present"

ansible control_node_1 -b -m user -a "name=admin3 uid=2008 password='$6$kMDN9Qqxhs0uyC0t$p/khv1evPaiBsS8tBGUIXLUpdf27vLJEQyw3Fk6BEv8qSNw2beA63.BwrE4f56SkIKguCCxc5t1I4P94lPTxt/' shell=/bin/sh state=present"
```

**Important**: If these users already exist with different UIDs, do not blindly rerun the commands. Check first:

```bash
ansible control_node_1 -b -m command -a "id dev1"
ansible control_node_1 -b -m command -a "id devops1"
ansible control_node_1 -b -m command -a "id admin1"
```

Changing an existing user's UID can affect file ownership. Apply the UID change only after taking an appropriate backup and confirming that UID `2000` through `2008` are available.

**Verify all users and UIDs**:

```bash
ansible control_node_1 -b -m shell -a "id dev1 && id dev2 && id dev3 && id devops1 && id devops2 && id devops3 && id admin1 && id admin2 && id admin3"
```

---

### Step 4: Set Password Aging Policy

```bash
ansible control_node_1 -b -m shell -a "for u in dev1 dev2 dev3 devops1 devops2 devops3 admin1 admin2 admin3; do chage -m 1 -M 90 -W 7 \$u; done"
```

**What it does**:

- Minimum days between password changes: 1.
- Maximum days before password expiry: 90.
- Warning days before expiry: 7.

**Verify**:

```bash
ansible control_node_1 -b -m command -a "chage -l dev1"
```

---

### Step 5: Set Home Directory Permissions

```bash
ansible control_node_1 -b -m file -a "path=/home/dev1 owner=dev1 group=dev-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/dev2 owner=dev2 group=dev-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/dev3 owner=dev3 group=dev-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/devops1 owner=devops1 group=devops-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/devops2 owner=devops2 group=devops-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/devops3 owner=devops3 group=devops-team mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/admin1 owner=admin1 group=admin-group mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/admin2 owner=admin2 group=admin-group mode=0750 state=directory"
ansible control_node_1 -b -m file -a "path=/home/admin3 owner=admin3 group=admin-group mode=0750 state=directory"
```

`0750` gives the owner full access, the group read/execute access, and others no access.

**Verify**:

```bash
ansible control_node_1 -b -m command -a "ls -la /home/"
```

---

### Step 6: Create Project Management Directory Structure

#### Base Directories

```bash
ansible control_node_1 -b -m file -a "path=/opt/project-management owner=root group=root mode=0755 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/teams owner=root group=root mode=0755 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/projects owner=root group=root mode=0755 state=directory"
```

#### Team Directories (with SGID bit - 2770)

```bash
ansible control_node_1 -b -m file -a "path=/opt/project-management/teams/dev-team owner=root group=dev-team mode=2770 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/teams/devops-team owner=root group=devops-team mode=2770 state=directory"
```

#### Project Directories (with SGID bit - 2770)

```bash
ansible control_node_1 -b -m file -a "path=/opt/project-management/projects/WebApp owner=root group=dev-team mode=2770 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/projects/API owner=root group=devops-team mode=2770 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/projects/Mobile owner=root group=dev-team mode=2770 state=directory"
```

#### Additional Directories

```bash
ansible control_node_1 -b -m file -a "path=/opt/project-management/shared-resources owner=root group=dev-team mode=2770 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/archive owner=root group=admin-group mode=2770 state=directory"
ansible control_node_1 -b -m file -a "path=/opt/project-management/admin-area owner=root group=admin-group mode=2770 state=directory"
```

**What SGID (2770) does**: New files created inherit the group ownership of the directory.

**Verify**:

```bash
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/"
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/teams/"
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/projects/"
```

---

### Step 7: Configure ACL Permissions

The assignment's permission matrix requires different access levels for multiple teams on the same directories. ACLs are used to represent these additional group-specific permissions, while SGID preserves group ownership for newly created content.

#### Team Directory ACLs

```bash
ansible control_node_1 -b -m shell -a "setfacl -m g:devops-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/teams/dev-team && setfacl -d -m g:devops-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/teams/dev-team"

ansible control_node_1 -b -m shell -a "setfacl -m g:dev-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/teams/devops-team && setfacl -d -m g:dev-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/teams/devops-team"
```

#### Project Directory ACLs

```bash
ansible control_node_1 -b -m shell -a "setfacl -m g:devops-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/projects/WebApp && setfacl -d -m g:devops-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/projects/WebApp"

ansible control_node_1 -b -m shell -a "setfacl -m g:dev-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/projects/API && setfacl -d -m g:dev-team:r-x,g:admin-group:r-x,m::rwx /opt/project-management/projects/API"

ansible control_node_1 -b -m shell -a "setfacl -m g:devops-team:rwx,g:admin-group:r-x,m::rwx /opt/project-management/projects/Mobile && setfacl -d -m g:devops-team:rwx,g:admin-group:r-x,m::rwx /opt/project-management/projects/Mobile"
```

#### Shared Resources and Archive ACLs

```bash
ansible control_node_1 -b -m shell -a "setfacl -m g:devops-team:rwx,g:admin-group:r-x,m::rwx /opt/project-management/shared-resources && setfacl -d -m g:devops-team:rwx,g:admin-group:r-x,m::rwx /opt/project-management/shared-resources"

ansible control_node_1 -b -m shell -a "setfacl -m g:dev-team:r-x,g:devops-team:r-x,m::rwx /opt/project-management/archive && setfacl -d -m g:dev-team:r-x,g:devops-team:r-x,m::rwx /opt/project-management/archive"
```

**ACL syntax**:

- `-m`: Modify access ACL entries.
- `-d`: Set default ACL entries inherited by newly created files/directories.
- `g:team:r-x`: Give a group read and execute/traverse access.
- `g:team:rwx`: Give a group read, write, and execute access.
- `m::rwx`: Set the ACL mask, which limits the effective permissions of named users and groups.

**Verify**:

```bash
ansible control_node_1 -b -m command -a "getfacl /opt/project-management/teams/dev-team"
ansible control_node_1 -b -m command -a "getfacl /opt/project-management/projects/WebApp"
```

---

### Step 8: Configure Sudo Access

```bash
ansible control_node_1 -b -m copy -a "content='%devops-team ALL=(ALL:ALL) ALL\n' dest=/etc/sudoers.d/devops-team mode=0440 validate='/usr/sbin/visudo -cf %s'"

ansible control_node_1 -b -m copy -a "content='%admin-group ALL=(ALL:ALL) ALL\n' dest=/etc/sudoers.d/admin-group mode=0440 validate='/usr/sbin/visudo -cf %s'"
```

**What it does**:

- Gives full sudo access to `devops-team` and `admin-group` members.
- `validate` checks sudoers file syntax before saving.
- `mode=0440` gives the sudoers files secure read-only permissions.

**Verify**:

```bash
ansible control_node_1 -b -m command -a "cat /etc/sudoers.d/devops-team"
ansible control_node_1 -b -m command -a "cat /etc/sudoers.d/admin-group"
ansible control_node_1 -b -m command -a "ls -la /etc/sudoers.d/"
```

---

## Complete Verification

### Quick Verification (All-in-One)

```bash
ansible control_node_1 -b -m shell -a "echo '=== GROUPS ===' && getent group | grep -E 'dev-team|devops-team|admin-group' && echo '=== USERS ===' && id dev1 && id devops1 && id admin1 && echo '=== SHELLS ===' && grep -E '^(dev|devops|admin)[1-3]:' /etc/passwd && echo '=== DIRECTORY STRUCTURE ===' && ls -la /opt/project-management/ && echo '=== SUDO ===' && cat /etc/sudoers.d/devops-team && cat /etc/sudoers.d/admin-group && echo '=== PACKAGES ===' && dpkg -l zsh acl | grep -E '^ii'"
```

### Detailed Verification by Category

**1. Groups**:

```bash
ansible control_node_1 -b -m shell -a "getent group | grep -E 'dev-team|devops-team|admin-group'"
```

**2. Users and UIDs**:

```bash
ansible control_node_1 -b -m command -a "id dev1 && id dev2 && id dev3 && id devops1 && id devops2 && id devops3 && id admin1 && id admin2 && id admin3"
```

**3. Shells**:

```bash
ansible control_node_1 -b -m shell -a "grep -E '^(dev|devops|admin)[1-3]:' /etc/passwd"
```

**4. Password Aging**:

```bash
ansible control_node_1 -b -m command -a "chage -l dev1"
```

**5. Home Directories**:

```bash
ansible control_node_1 -b -m command -a "ls -la /home/"
```

**6. Project Structure**:

```bash
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/"
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/teams/"
ansible control_node_1 -b -m command -a "ls -la /opt/project-management/projects/"
```

**7. ACLs**:

```bash
ansible control_node_1 -b -m command -a "getfacl /opt/project-management/teams/dev-team"
ansible control_node_1 -b -m command -a "getfacl /opt/project-management/projects/WebApp"
```

**8. Sudo**:

```bash
ansible control_node_1 -b -m command -a "ls -la /etc/sudoers.d/"
ansible control_node_1 -b -m command -a "cat /etc/sudoers.d/devops-team"
ansible control_node_1 -b -m command -a "cat /etc/sudoers.d/admin-group"
```

**9. Packages**:

```bash
ansible control_node_1 -b -m command -a "dpkg -l zsh acl"
```

---

## Summary

| Step | Task | Commands | Status |
|------|------|----------|--------|
| 0 | Environment setup (locale, inventory) | 2 setup steps | ✅ |
| 1 | Install packages (`zsh`, `acl`) | 1 | ✅ |
| 2 | Create groups | 3 | ✅ |
| 3 | Create users with UIDs `2000`–`2008` | 9 | ✅ |
| 4 | Set password aging policy | 1 | ✅ |
| 5 | Set home directory permissions | 9 | ✅ |
| 6 | Create project structure | 11 | ✅ |
| 7 | Configure ACLs | 7 | ✅ |
| 8 | Configure sudo access | 2 | ✅ |
| **Total** | | **45 commands** | ✅ |

---

## Key Points

1. All commands use `-b` for privilege escalation.
2. The password hash uses SHA-512 crypt format and starts with `$6$`.
3. User UIDs are explicitly assigned from `2000` through `2008` to satisfy the assignment requirement.
4. The SGID bit (`2770`) ensures new files inherit the directory group ownership.
5. ACLs provide additional group-specific access levels required by the permission matrix.
6. Default ACLs (`-d`) ensure new files/directories inherit the configured permissions.
7. Sudoers files use mode `0440` for security.
8. `visudo -cf` validation helps prevent sudoers syntax errors.

---

## Troubleshooting

### Locale Error

```bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8
```

### Inventory Not Found

```bash
export ANSIBLE_CONFIG=/home/happy123/devops/ansible/ansible.cfg
```

### Host Pattern Not Matching

Make sure you are using the correct host pattern from the inventory. In this assignment, it is `control_node_1`:

```bash
ansible control_node_1 -b -m command -a "id dev1"
```

---

**Assignment Status**: ✅ **COMPLETED SUCCESSFULLY**

**Execution Method**: Ansible ad-hoc commands only (no playbooks).
