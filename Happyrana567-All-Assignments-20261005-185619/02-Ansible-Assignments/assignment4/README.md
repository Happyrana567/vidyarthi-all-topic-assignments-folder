## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 4 --- System Manager Ansible Role

## 📌 Objective

Create a reusable Ansible role named **`system_manager`** that can
manage common system-level configuration on Linux virtual machines.

The role is required to provide these four core capabilities:

1.  **Software Management** --- manage software/packages that need to be
    installed.
2.  **User Management** --- manage users on the system.
3.  **Git Repository Management** --- manage various Git repositories.
4.  **Directory Structure Management** --- ensure required folder
    structures exist on a VM.

The implementation is variable-driven so that managed resources can be
changed from the role defaults without rewriting the task logic.

------------------------------------------------------------------------

## 📋 Assignment Requirements

  Task     Requirement                            Status
  -------- -------------------------------------- --------------
  Task 1   Manage software/packages               ✅ Completed
  Task 2   Manage system users                    ✅ Completed
  Task 3   Manage Git repositories                ✅ Completed
  Task 4   Manage required directory structures   ✅ Completed

------------------------------------------------------------------------

## 🛠️ Technologies and Tools

-   Ansible
-   Ansible Roles
-   YAML
-   Linux
-   APT package manager
-   Git
-   SSH
-   Ubuntu/Linux managed nodes

### Managed Nodes

The role was executed against:

``` text
control_node_1
control_node_2
control_node_3
```

------------------------------------------------------------------------

# 1. Project Structure

The final Assignment 4 structure is:

``` text
assignment4/
├── ansible.cfg
├── inventory/
│   └── hosts.ini
├── playbooks/
│   ├── directory_management.yml
│   ├── git_management.yml
│   ├── software_management.yml
│   └── user_management.yml
├── roles/
│   └── system_manager/
│       ├── README.md
│       ├── defaults/
│       │   └── main.yml
│       ├── files/
│       ├── handlers/
│       │   └── main.yml
│       ├── meta/
│       │   └── main.yml
│       ├── tasks/
│       │   └── main.yml
│       ├── templates/
│       ├── tests/
│       │   ├── inventory
│       │   └── test.yml
│       └── vars/
│           └── main.yml
└── screenshots/
    ├── Task4_Directory_Structure_Management_Complete.png
    ├── prerequisite.png
    ├── task1_software_management_execution.png
    ├── task2_user_management_execution.png
    └── task3_git_repository_management_execution.png
```

------------------------------------------------------------------------

# 2. Prerequisites and Environment Verification

Before implementing the four assignment requirements, the Ansible
environment was verified.

The project uses a local `ansible.cfg` so that the Assignment 4
inventory and custom role are automatically selected.

## `ansible.cfg`

``` ini
[defaults]
inventory = inventory/hosts.ini
host_key_checking = False
roles_path = roles
```

### Configuration Purpose

-   `inventory` points Ansible to the project inventory.
-   `host_key_checking = False` prevents SSH host-key prompts in this
    lab environment.
-   `roles_path = roles` tells Ansible to search the project's `roles/`
    directory for custom roles.

The configuration was verified using:

``` bash
ansible-config dump --only-changed | grep -E 'CONFIG_FILE|HOST_KEY_CHECKING|INVENTORY|ROLES_PATH'
```

The verification confirmed that the project-local configuration file and
role path were being used.

### Connectivity Verification

The managed hosts were tested using:

``` bash
ansible managed -m ping
```

All three managed nodes returned:

``` text
SUCCESS
"ping": "pong"
```

### Screenshot --- Prerequisite Evidence

![Prerequisite Verification](screenshots/prerequisite.png)

**Screenshot:** `screenshots/prerequisite.png`

This screenshot provides the prerequisite/environment verification
evidence.

------------------------------------------------------------------------

# 3. Creating the System Manager Role

The role follows the standard Ansible role structure:

``` text
roles/system_manager/
```

The important implementation files are:

``` text
roles/system_manager/defaults/main.yml
roles/system_manager/tasks/main.yml
```

The defaults file contains the resources that the role should manage,
while the tasks file contains the Ansible modules that enforce the
desired state.

The role is invoked from the dedicated playbooks under:

``` text
playbooks/
```

------------------------------------------------------------------------

# Task 1 --- Software Management

## 4. What is Asked?

The first requirement is:

> The System Manager role should be able to manage software that needs
> to be installed.

The implementation manages these packages:

``` text
git
curl
vim
unzip
```

------------------------------------------------------------------------

## 5. Software Variables

The package list is defined in:

``` text
roles/system_manager/defaults/main.yml
```

``` yaml
---
# Packages managed by the system_manager role
system_manager_packages:
  - git
  - curl
  - vim
  - unzip
```

Using a variable allows the package list to be modified without changing
the task itself.

------------------------------------------------------------------------

## 6. Software Management Task

The software-management task is defined in:

``` text
roles/system_manager/tasks/main.yml
```

``` yaml
- name: Install and manage required software packages
  ansible.builtin.apt:
    name: "{{ system_manager_packages }}"
    state: present
    update_cache: true
    cache_valid_time: 3600
```

### Module Explanation

`ansible.builtin.apt` is used to manage packages on Debian/Ubuntu
systems.

-   `name` --- receives the package list.
-   `state: present` --- ensures the packages are installed.
-   `update_cache: true` --- updates the APT package cache.
-   `cache_valid_time: 3600` --- keeps the cache valid for one hour.

------------------------------------------------------------------------

## 7. Software Management Playbook

The dedicated playbook is:

``` text
playbooks/software_management.yml
```

``` yaml
---
- name: Assignment 4 - Software Management
  hosts: managed
  become: true

  roles:
    - system_manager
```

`become: true` provides the required privileges for package management.

------------------------------------------------------------------------

## 8. Syntax Validation

The playbook syntax was checked using:

``` bash
ansible-playbook --syntax-check playbooks/software_management.yml
```

The syntax check completed successfully:

``` text
playbook: playbooks/software_management.yml
```

------------------------------------------------------------------------

## 9. Software Management Execution

The playbook was executed against all managed nodes.

The task:

``` text
TASK [system_manager : Install and manage required software packages]
```

completed successfully for:

``` text
control_node_1
control_node_2
control_node_3
```

The execution completed with:

``` text
failed=0
unreachable=0
```

### Screenshot --- Task 1 Evidence

![Task 1 --- Software
Management](screenshots/task1_software_management_execution.png)

**Screenshot:** `screenshots/task1_software_management_execution.png`

The screenshot shows the role structure, software variables,
software-management task, playbook, syntax validation, and successful
execution.

------------------------------------------------------------------------

# Task 2 --- User Management

## 10. What is Asked?

The second requirement is:

> The System Manager role should be able to manage users on the system.

The implementation manages the following user:

``` text
ansibleuser
```

with:

``` text
Shell: /bin/bash
Home directory: created
```

------------------------------------------------------------------------

## 11. User Variables

The user configuration is stored in:

``` text
roles/system_manager/defaults/main.yml
```

``` yaml
# Users managed by the system_manager role
system_manager_users:
  - name: ansibleuser
    shell: /bin/bash
    create_home: true
```

Because users are defined as a list, additional users can be added
without changing the task logic.

------------------------------------------------------------------------

## 12. User Management Task

The user-management task uses the Ansible `user` module:

``` yaml
- name: Manage system users
  ansible.builtin.user:
    name: "{{ item.name }}"
    shell: "{{ item.shell }}"
    create_home: "{{ item.create_home }}"
    state: present
  loop: "{{ system_manager_users }}"
  tags:
    - users
```

### Module Explanation

-   `ansible.builtin.user` manages Linux users.
-   `name` specifies the username.
-   `shell` specifies the login shell.
-   `create_home` controls creation of the user's home directory.
-   `state: present` ensures the user exists.
-   `loop` allows multiple users to be managed.
-   `tags: users` allows this portion of the role to be executed
    independently.

------------------------------------------------------------------------

## 13. User Management Playbook

The dedicated playbook is:

``` text
playbooks/user_management.yml
```

The role can be executed for the user-management requirement using the
`users` tag:

``` bash
ansible-playbook playbooks/user_management.yml --tags users
```

------------------------------------------------------------------------

## 14. User Management Verification

The user-management execution was completed successfully against the
managed nodes.

### Screenshot --- Task 2 Evidence

![Task 2 --- User
Management](screenshots/task2_user_management_execution.png)

**Screenshot:** `screenshots/task2_user_management_execution.png`

This screenshot provides the execution evidence for the user-management
requirement.

------------------------------------------------------------------------

# Task 3 --- Git Repository Management

## 15. What is Asked?

The third requirement is:

> The System Manager role should be able to manage various Git
> repositories.

The implementation manages:

``` text
Repository:
https://github.com/ansible/ansible-examples.git

Destination:
/opt/ansible-examples

Version:
master
```

------------------------------------------------------------------------

## 16. Git Repository Variables

The Git repository configuration is stored in:

``` text
roles/system_manager/defaults/main.yml
```

``` yaml
# Git repositories managed by the system_manager role
system_manager_git_repositories:
  - repo: https://github.com/ansible/ansible-examples.git
    dest: /opt/ansible-examples
    version: master
```

The list-based structure allows additional repositories to be managed by
adding more entries.

------------------------------------------------------------------------

## 17. Git Management Task

The role uses the Ansible Git module:

``` yaml
- name: Manage Git repositories
  ansible.builtin.git:
    repo: "{{ item.repo }}"
    dest: "{{ item.dest }}"
    version: "{{ item.version }}"
    update: true
  loop: "{{ system_manager_git_repositories }}"
  tags:
    - git
```

### Module Explanation

-   `ansible.builtin.git` manages Git repositories.
-   `repo` specifies the source repository.
-   `dest` specifies the destination directory.
-   `version` specifies the required branch/version.
-   `update: true` allows the repository to be updated.
-   `loop` allows multiple repositories to be managed.
-   `tags: git` allows independent execution of Git management.

------------------------------------------------------------------------

## 18. Git Management Playbook

The dedicated playbook is:

``` text
playbooks/git_management.yml
```

The Git task can be executed independently using:

``` bash
ansible-playbook playbooks/git_management.yml --tags git
```

The repository was managed at:

``` text
/opt/ansible-examples
```

------------------------------------------------------------------------

## 19. Git Repository Verification

The Git management task completed successfully on the managed nodes and
the repository state was verified.

### Screenshot --- Task 3 Evidence

![Task 3 --- Git Repository
Management](screenshots/task3_git_repository_management_execution.png)

**Screenshot:**
`screenshots/task3_git_repository_management_execution.png`

This screenshot provides the Git repository management execution and
verification evidence.

------------------------------------------------------------------------

# Task 4 --- Directory Structure Management

## 20. What is Asked?

The fourth requirement is:

> Various folder structures that should exist on a VM.

The implementation ensures that the following directory structure exists
on each managed VM:

``` text
/opt/system_manager
├── bin
├── config
├── data
├── logs
└── tmp
```

------------------------------------------------------------------------

## 21. Directory Variables

The directory structure is defined in:

``` text
roles/system_manager/defaults/main.yml
```

``` yaml
# Directory structures managed by the system_manager role
system_manager_directories:
  - /opt/system_manager
  - /opt/system_manager/bin
  - /opt/system_manager/config
  - /opt/system_manager/data
  - /opt/system_manager/logs
  - /opt/system_manager/tmp
```

------------------------------------------------------------------------

## 22. Directory Management Task

The directory-management task uses the Ansible `file` module:

``` yaml
- name: Manage required system directory structure
  ansible.builtin.file:
    path: "{{ item }}"
    state: directory
    owner: root
    group: root
    mode: '0755'
  loop: "{{ system_manager_directories }}"
  tags:
    - directories
```

### Module Explanation

-   `ansible.builtin.file` manages files and directories.
-   `path` receives each directory path.
-   `state: directory` ensures the directory exists.
-   `owner: root` sets ownership.
-   `group: root` sets group ownership.
-   `mode: '0755'` sets directory permissions.
-   `loop` processes every configured directory.
-   `tags: directories` allows independent execution.

------------------------------------------------------------------------

## 23. Directory Management Playbook

The dedicated playbook is:

``` text
playbooks/directory_management.yml
```

``` yaml
---
- name: Assignment 4 - Directory Structure Management
  hosts: managed
  become: true

  roles:
    - system_manager
```

------------------------------------------------------------------------

## 24. Syntax Validation

The playbook syntax was checked using:

``` bash
ansible-playbook --syntax-check playbooks/directory_management.yml
```

The syntax check completed successfully:

``` text
playbook: playbooks/directory_management.yml
```

------------------------------------------------------------------------

## 25. Directory Structure Execution

The directory-management task was executed using the `directories` tag:

``` bash
ansible-playbook playbooks/directory_management.yml --tags directories
```

The task successfully processed the configured directory list on:

``` text
control_node_1
control_node_2
control_node_3
```

The initial execution created the required directories.

------------------------------------------------------------------------

## 26. Directory Structure Verification

The resulting directory structure was verified with:

``` bash
ansible managed -b -m shell -a 'find /opt/system_manager -type d -print | sort'
```

The expected structure was confirmed:

``` text
/opt/system_manager
/opt/system_manager/bin
/opt/system_manager/config
/opt/system_manager/data
/opt/system_manager/logs
/opt/system_manager/tmp
```

Ownership and permissions were also checked with:

``` bash
ansible managed -b -m shell -a 'find /opt/system_manager -type d -printf "%M %u:%g %p\n" | sort'
```

The directories were confirmed as:

``` text
drwxr-xr-x root:root
```

------------------------------------------------------------------------

## 27. Idempotency Verification

The directory playbook was executed again:

``` bash
ansible-playbook playbooks/directory_management.yml --tags directories
```

The second execution returned:

``` text
changed=0
failed=0
unreachable=0
```

This confirms that the required directory structure was already in the
desired state and Ansible did not make unnecessary changes.

### Screenshot --- Task 4 Evidence

![Task 4 --- Directory Structure
Management](screenshots/Task4_Directory_Structure_Management_Complete.png)

**Screenshot:**
`screenshots/Task4_Directory_Structure_Management_Complete.png`

This is the complete Task 4 evidence screenshot showing the
directory-management implementation, execution, verification,
permissions/ownership checks, and idempotent re-execution.

------------------------------------------------------------------------

# 28. Complete `system_manager` Role Logic

The role combines all four required management functions in:

``` text
roles/system_manager/tasks/main.yml
```

The four Ansible modules used are:

  Requirement   Ansible Module           Purpose
  ------------- ------------------------ ---------------------------
  Software      `ansible.builtin.apt`    Install/manage packages
  Users         `ansible.builtin.user`   Create/manage users
  Git           `ansible.builtin.git`    Clone/update repositories
  Directories   `ansible.builtin.file`   Create/manage directories

The corresponding variables are maintained in:

``` text
roles/system_manager/defaults/main.yml
```

This separation between **configuration data** and **task logic** makes
the role reusable.

------------------------------------------------------------------------

# 29. Tags

The role uses tags for independent management of individual
requirements:

  Tag             Function
  --------------- --------------------------------
  `users`         User management
  `git`           Git repository management
  `directories`   Directory structure management

Examples:

``` bash
ansible-playbook playbooks/user_management.yml --tags users
```

``` bash
ansible-playbook playbooks/git_management.yml --tags git
```

``` bash
ansible-playbook playbooks/directory_management.yml --tags directories
```

------------------------------------------------------------------------

# 30. Idempotency

The implementation demonstrates Ansible's idempotent behavior.

For example, after the directory structure had already been created,
running:

``` bash
ansible-playbook playbooks/directory_management.yml --tags directories
```

again resulted in:

``` text
changed=0
failed=0
unreachable=0
```

Therefore, the role maintains the desired state without repeatedly
recreating existing resources.

------------------------------------------------------------------------

# 31. Execution Evidence

All assignment evidence is stored inside the repository:

``` text
screenshots/
```

### Evidence Files

``` text
screenshots/
├── prerequisite.png
├── task1_software_management_execution.png
├── task2_user_management_execution.png
├── task3_git_repository_management_execution.png
└── Task4_Directory_Structure_Management_Complete.png
```

  -----------------------------------------------------------------------------------------
  Screenshot                                            Purpose
  ----------------------------------------------------- -----------------------------------
  `prerequisite.png`                                    Ansible configuration and
                                                        managed-host
                                                        connectivity/prerequisite
                                                        verification

  `task1_software_management_execution.png`             Task 1 software-management
                                                        implementation and execution

  `task2_user_management_execution.png`                 Task 2 user-management
                                                        implementation and execution

  `task3_git_repository_management_execution.png`       Task 3 Git repository-management
                                                        implementation and execution

  `Task4_Directory_Structure_Management_Complete.png`   Task 4 complete
                                                        directory-management
                                                        implementation, execution, and
                                                        verification
  -----------------------------------------------------------------------------------------

------------------------------------------------------------------------

# 32. Final Assignment Status

  Requirement                     Implementation           Result
  ------------------------------- ------------------------ ---------
  System Manager role             `roles/system_manager`   ✅ PASS
  Software management             `ansible.builtin.apt`    ✅ PASS
  User management                 `ansible.builtin.user`   ✅ PASS
  Git repository management       `ansible.builtin.git`    ✅ PASS
  Directory management            `ansible.builtin.file`   ✅ PASS
  Variable-driven configuration   `defaults/main.yml`      ✅ PASS
  Dedicated playbooks             `playbooks/`             ✅ PASS
  Independent task execution      Ansible tags             ✅ PASS
  Directory idempotency           Second run `changed=0`   ✅ PASS
  Multi-node execution            3 managed nodes          ✅ PASS

------------------------------------------------------------------------

# 33. Conclusion

Assignment 4 successfully implements a reusable **`system_manager`
Ansible role** capable of managing the four required system-level
resources:

``` text
Software
   ↓
Users
   ↓
Git Repositories
   ↓
Directory Structures
```

The role uses Ansible's built-in modules:

``` text
apt    → Software management
user   → User management
git    → Git repository management
file   → Directory management
```

The implementation is **reusable, variable-driven, tag-enabled,
multi-node capable, and idempotent**.

## ✅ Assignment 4 --- Completed Successfully
