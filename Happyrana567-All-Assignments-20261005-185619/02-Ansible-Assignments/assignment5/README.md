## Author

[svg](https://github.com/OT-MyGurukulam/Ansible_35/tree/Happyrana567#author)

**Happy Rana**

- GitHub: [@Happyrana567](https://github.com/Happyrana567)
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com)
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)

# Ansible Assignment 5 — Redis Role for Ubuntu and Red Hat

## 1. Assignment Overview

This assignment demonstrates the use of an **Ansible Role** to install and configure **Redis** across different Linux operating-system families.

The implementation uses:

- Ansible Role structure
- OS-specific variables
- Conditional package installation
- Jinja2 templating
- Ansible handlers
- Separate playbooks for Ubuntu, Red Hat/CentOS, and all Linux hosts
- OS-specific Python interpreter selection
- Redis configuration deployment
- Service restart and verification
- Ansible execution and verification commands

The final implementation is organized so that the same `redis` role can be reused against both Debian-family and Red Hat-family systems.

---

# 2. Assignment Objectives

The implementation demonstrates the following Ansible concepts:

- Creating and organizing an Ansible Role
- Using the standard role directory structure
- Using role defaults
- Using OS-specific variables
- Installing packages conditionally according to `ansible_os_family`
- Deploying a configuration file through a Jinja2 template
- Using a handler to restart Redis after configuration changes
- Creating OS-specific playbooks
- Creating a playbook that targets all Linux systems
- Selecting the correct Python interpreter for the Red Hat node
- Running playbook syntax checks
- Verifying Redis installation
- Verifying Redis service status
- Verifying successful role execution

---

# 3. Environment Used

| Component | Configuration |
|---|---|
| Configuration Management | Ansible |
| Ansible Core | 2.17.14 |
| Control Machine | Ubuntu Linux |
| Debian-family Managed Node | `ubuntu-node` |
| Red Hat-family Managed Node | `red-hat-node` |
| Ubuntu Python Interpreter | `/usr/bin/python3` |
| Red Hat Python Interpreter | `/usr/bin/python3.11` |
| Redis on Ubuntu | Redis 8.0.5 |
| Redis on Red Hat | Redis 5.0.3 |
| Inventory Group | `all_linux` |
| Redis Role | `roles/redis` |
| Configuration Template | `roles/redis/templates/redis.conf.j2` |

The Red Hat node required Python 3.11 for Ansible module execution. The final verification confirms Python **3.11.13** at `/usr/bin/python3.11`.

---

# 4. Assignment Directory Structure

The completed Assignment 5 directory contains the following structure:

```text
assignment5/
├── README.md
├── ansible.cfg
├── inventory/
│   └── hosts.ini
├── playbooks/
│   ├── all.yml
│   ├── redhat.yml
│   ├── redis.yml
│   ├── task4.yml
│   ├── task5.yml
│   └── ubuntu.yml
├── roles/
│   └── redis/
│       ├── README.md
│       ├── defaults/
│       │   └── main.yml
│       ├── handlers/
│       │   └── main.yml
│       ├── meta/
│       │   └── main.yml
│       ├── tasks/
│       │   └── main.yml
│       ├── templates/
│       │   └── redis.conf.j2
│       ├── tests/
│       │   ├── inventory
│       │   └── test.yml
│       └── vars/
│           ├── Debian.yml
│           └── RedHat.yml
└── screenshots/
    ├── task0.png
    ├── task1.png
    ├── task2.png
    ├── task3.png
    ├── task4.png
    ├── task5.png
    ├── task6.png
    ├── task7.png
    ├── task8.png
    └── task9.png
```

The role follows the standard Ansible role layout. The important role components are:

| Directory/File | Purpose |
|---|---|
| `defaults/main.yml` | Default Redis variables |
| `tasks/main.yml` | Main Redis installation/configuration tasks |
| `handlers/main.yml` | Redis restart handler |
| `templates/redis.conf.j2` | Jinja2 Redis configuration template |
| `vars/Debian.yml` | Debian-family Redis package variables |
| `vars/RedHat.yml` | Red Hat-family Redis package variables |
| `meta/main.yml` | Role metadata |
| `tests/` | Role test structure |

---

# 5. Inventory and Host Organization

The inventory contains the managed Linux systems and organizes them under the `all_linux` group.

The implementation uses:

```text
ubuntu-node
red-hat-node
```

The host organization allows the same role to be used for both operating-system families while the role itself decides which package-management logic should run.

---

# 6. Task-by-Task Implementation

## Task 0 — Prepare the Ansible Assignment Environment

### 1. What is asked?

Prepare the Assignment 5 Ansible project with its configuration, inventory, playbooks, role structure, and screenshot evidence directory.

### 2. What was implemented?

The assignment was organized under:

```text
~/devops/ansible/Ansible_35/assignment5
```

The project contains the Ansible configuration file, inventory, multiple playbooks, the reusable `redis` role, and execution screenshots.

### 3. Result

The completed project contains the required Ansible project structure and the `redis` role.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task0.png`

![Task 0](screenshots/task0.png)

---

## Task 1 — Configure the Ansible Inventory

### 1. What is asked?

Configure the managed Linux hosts so that Ansible can identify and target the Ubuntu and Red Hat systems.

### 2. What was implemented?

The inventory was configured with:

```text
ubuntu-node
red-hat-node
```

and the hosts were organized under the Linux host group used by the playbooks.

### 3. Commands used

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg ansible-inventory --graph
```

The inventory graph was used to confirm the host organization before executing the Redis automation.

### 4. Result

The inventory correctly identifies the Ubuntu and Red Hat managed nodes.

### 5. Screenshot proving execution

**Screenshot path:** `screenshots/task1.png`

![Task 1](screenshots/task1.png)

---

## Task 2 — Create the Redis Ansible Role

### 1. What is asked?

Create a reusable Ansible Role for installing and configuring Redis.

### 2. What was implemented?

A dedicated role was created:

```text
roles/redis/
```

The role contains the standard Ansible directories:

```text
defaults/
handlers/
meta/
tasks/
templates/
tests/
vars/
```

The role separates reusable Redis automation from the individual playbooks.

### 3. Important role components

```text
roles/redis/defaults/main.yml
roles/redis/tasks/main.yml
roles/redis/handlers/main.yml
roles/redis/templates/redis.conf.j2
roles/redis/vars/Debian.yml
roles/redis/vars/RedHat.yml
```

### 4. Result

The Redis automation was organized as a reusable Ansible Role rather than placing all configuration directly inside one playbook.

### 5. Screenshot proving execution

**Screenshot path:** `screenshots/task2.png`

![Task 2](screenshots/task2.png)

---

## Task 3 — Configure OS-Specific Redis Installation

### 1. What is asked?

Install Redis correctly on both Debian-family and Red Hat-family Linux systems.

### 2. What was implemented?

The Redis role contains separate OS-specific variables:

```text
roles/redis/vars/Debian.yml
roles/redis/vars/RedHat.yml
```

The role's task file uses `ansible_os_family` to select the appropriate package-management operation.

The implemented logic distinguishes:

```text
Debian → apt
RedHat → dnf
```

### 3. Result

The role can use the appropriate package manager according to the operating-system family.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task3.png`

![Task 3](screenshots/task3.png)

---

## Task 4 — Configure Redis Role Variables and Jinja2 Template

### 1. What is asked?

Define Redis configuration values and use a Jinja2 template to generate the Redis configuration.

### 2. What was implemented?

Default Redis package versions were defined in:

```text
roles/redis/defaults/main.yml
```

The role uses:

```text
roles/redis/templates/redis.conf.j2
```

to deploy the Redis configuration.

The configuration template is rendered by Ansible instead of maintaining a separate static configuration for each managed host.

### 3. Result

The Redis role contains centralized variables and a reusable Jinja2 configuration template.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task4.png`

![Task 4](screenshots/task4.png)

---

# 7. Verification and Execution

## Task 5 — Verify the Python Interpreter on the Red Hat Node

### 1. What is asked?

Verify that the Red Hat managed node is using the required Python interpreter for Ansible module execution.

### 2. What was done?

The Red Hat node was explicitly tested with:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible redhat \
-e 'ansible_python_interpreter=/usr/bin/python3.11' \
-m ansible.builtin.setup \
-a 'filter=ansible_python_version'
```

The interpreter path was also checked:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible redhat \
-e 'ansible_python_interpreter=/usr/bin/python3.11' \
-m ansible.builtin.command \
-a 'python3.11 --version'
```

and:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible redhat \
-e 'ansible_python_interpreter=/usr/bin/python3.11' \
-m ansible.builtin.command \
-a 'readlink -f /usr/bin/python3.11'
```

### 3. Result

The Red Hat node reported:

```text
Python 3.11.13
```

and the interpreter path was verified as:

```text
/usr/bin/python3.11
```

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task5.png`

![Task 5](screenshots/task5.png)

---

## Task 6 — Verify the Redis Service

### 1. What is asked?

Verify that the Redis service is running after the configuration and restart operation.

### 2. What was done?

The Redis service was restarted and its status was checked using:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible redhat -m raw \
-a 'systemctl restart redis && systemctl is-active redis'
```

### 3. Result

The command returned:

```text
active
```

This confirms that Redis was running successfully on the Red Hat node.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task6.png`

![Task 6](screenshots/task6.png)

---

## Task 7 — Verify Playbook Targeting

### 1. What is asked?

Verify that the individual playbooks target the intended hosts.

### 2. What was done?

The playbooks were inspected using:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible-playbook playbooks/ubuntu.yml --list-hosts

ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible-playbook playbooks/redhat.yml --list-hosts

ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible-playbook playbooks/all.yml --list-hosts
```

### 3. Result

The targeting was verified as:

```text
ubuntu.yml
└── ubuntu-node

redhat.yml
└── red-hat-node

all.yml
├── red-hat-node
└── ubuntu-node
```

This confirms that the playbooks are targeting the intended systems.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task7.png`

![Task 7](screenshots/task7.png)

---

## Task 8 — Verify Redis Installation on Both Linux Systems

### 1. What is asked?

Verify that Redis was successfully installed on both managed Linux systems.

### 2. What was done?

Redis was checked directly on all Linux hosts with:

```bash
ANSIBLE_CONFIG=$(pwd)/ansible.cfg \
ansible all_linux -m raw -a 'redis-server --version'
```

### 3. Result

The verification returned:

```text
ubuntu-node
Redis server v=8.0.5

red-hat-node
Redis server v=5.0.3
```

This confirms that Redis is installed and executable on both managed nodes.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task8.png`

![Task 8](screenshots/task8.png)

---

## Task 9 — Execute and Verify the Redis Role

### 1. What is asked?

Execute the Redis role and verify that the configuration is deployed successfully on both Ubuntu and Red Hat systems.

### 2. What was done?

The Redis role was executed against both Linux hosts.

During execution:

```text
Load Redis role defaults
Deploy Redis configuration
Restart Redis
```

were completed for both managed nodes.

The handler:

```text
Restart Redis
```

was triggered after the configuration deployment.

### 3. Result

The final play recap showed:

```text
red-hat-node : ok=3 changed=2 unreachable=0 failed=0
ubuntu-node  : ok=3 changed=2 unreachable=0 failed=0
```

Therefore:

- Both hosts were reachable.
- The Redis role completed successfully.
- Redis configuration was deployed.
- The restart handler executed.
- No task failed.
- No host was unreachable.

### 4. Screenshot proving execution

**Screenshot path:** `screenshots/task9.png`

![Task 9](screenshots/task9.png)

---

# 8. Final Verification — What Was Required, What Was Done, Result

## What was required?

Verify that the Redis role was successfully implemented on both Ubuntu and Red Hat systems.

## What was done?

The Redis role was executed against both managed nodes. Redis configuration was deployed and the Redis restart handler was triggered.

## Result

Both hosts completed successfully with:

```text
unreachable=0
failed=0
```

The final execution confirms successful implementation of the Redis role on both operating-system families.

![Final Verification](screenshots/task9.png)

---

# 9. Redis Configuration Verification

The deployed Redis configuration was also checked directly on the managed systems.

The verification output confirmed Redis configuration values including:

```text
bind 127.0.0.1
port 6379
protected-mode yes
timeout 0
appendonly yes
```

The configuration was therefore not only generated by the role but also present on the managed hosts.

---

# 10. Important Ansible Concepts Demonstrated

## Ansible Role

The Redis automation is organized inside:

```text
roles/redis/
```

This separates reusable automation into standard role components.

## OS-Specific Variables

The role contains:

```text
vars/Debian.yml
vars/RedHat.yml
```

This allows different package versions and package-management requirements to be maintained for different operating-system families.

## Conditional Tasks

The role checks:

```yaml
ansible_os_family
```

to decide whether the Debian-family or Red Hat-family installation task should execute.

## Jinja2 Template

Redis configuration is generated from:

```text
templates/redis.conf.j2
```

This allows configuration values to be managed through Ansible variables.

## Handler

The role contains a Redis restart handler.

The handler is triggered after configuration changes so that Redis can reload the deployed configuration.

## Python Interpreter Selection

The Red Hat node uses:

```text
/usr/bin/python3.11
```

while the Ubuntu node uses:

```text
/usr/bin/python3
```

This was necessary to ensure that Ansible modules execute correctly on the respective managed systems.

---

# 11. Final Verification Checklist

- [x] Assignment 5 project structure created
- [x] Ansible configuration available
- [x] Inventory configured
- [x] Ubuntu managed node configured
- [x] Red Hat managed node configured
- [x] Redis Ansible Role created
- [x] Role defaults configured
- [x] Debian-family variables configured
- [x] Red Hat-family variables configured
- [x] Redis installation tasks configured
- [x] Redis Jinja2 configuration template created
- [x] Redis restart handler configured
- [x] Ubuntu playbook created
- [x] Red Hat playbook created
- [x] All-Linux playbook created
- [x] Playbook syntax verified
- [x] Red Hat Python 3.11 interpreter verified
- [x] Redis version verified on Ubuntu
- [x] Redis version verified on Red Hat
- [x] Redis service verified as active
- [x] Redis configuration verified
- [x] Redis role executed successfully
- [x] Final play recap shows `failed=0`
- [x] Final play recap shows `unreachable=0`
- [x] Execution screenshots stored under `screenshots/`

---

# 12. Conclusion

Assignment 5 demonstrates how **Ansible Roles** can be used to create reusable, OS-aware automation for Redis.

The final implementation separates:

```text
Role logic
├── defaults
├── tasks
├── handlers
├── templates
├── vars
└── tests
```

from:

```text
Playbook execution
├── ubuntu.yml
├── redhat.yml
└── all.yml
```

The implementation successfully handles the differences between Debian-family and Red Hat-family systems while maintaining a common Redis role.

The final verification confirms that Redis is installed, configured, running, and successfully managed through Ansible on both Linux systems.

**Assignment 5 implementation and verification completed successfully.** ✅
