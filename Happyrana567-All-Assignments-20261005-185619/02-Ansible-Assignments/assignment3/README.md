## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 3 — AWS Infrastructure and Spring3HibernateApp Deployment Using Ansible

## 1. Assignment Overview

### Objective

The objective of this assignment is to use **Ansible automation** to create the required AWS infrastructure and deploy the **Spring3HibernateApp** application on the created EC2 instance.

The complete workflow is automated through an Ansible playbook.

The assignment requires the following:

1. Create the required AWS infrastructure using Ansible.
2. Create a VPC.
3. Create an application subnet.
4. Create and attach an Internet Gateway.
5. Create a public route table.
6. Create a Security Group.
7. Launch an EC2 instance.
8. Install MySQL on the EC2 instance.
9. Install JDK 11.
10. Build the Spring3HibernateApp WAR file using Maven.
11. Install Apache Tomcat 7.
12. Deploy the generated WAR file to `/opt/tomcat/apache-tomcat-7.0.108/webapps/`.
13. Restart the Tomcat service.
14. Verify that Tomcat is running.
15. Verify that port `8080` is available.
16. Verify that Spring3HibernateApp is successfully deployed and responding with HTTP `200`.

The application source used for this assignment is **Spring3HibernateApp**.

Repository: `https://github.com/opstree/spring3hibernate`

---

## 2. Automation Approach

Instead of manually creating the infrastructure and installing every software component through separate commands, this assignment uses **Ansible Playbook automation**.

The playbook is divided logically into two major parts:

```text
Ansible Playbook
│
├── Play 1: AWS Infrastructure
│   ├── Create VPC
│   ├── Create Subnet
│   ├── Create Internet Gateway
│   ├── Create Route Table
│   ├── Create Security Group
│   └── Launch EC2 Instance
│
└── Play 2: Application Setup
    ├── Install MySQL
    ├── Start MySQL
    ├── Install JDK 11
    ├── Build WAR using Maven
    ├── Verify WAR
    ├── Install Tomcat
    ├── Create Tomcat directory
    ├── Extract Tomcat
    ├── Create systemd service
    ├── Reload systemd
    ├── Deploy WAR
    ├── Restart Tomcat
    └── Verify application
```

This demonstrates the main benefit of Ansible:

> **Infrastructure creation, configuration, application deployment, service management, and verification can be defined as repeatable automation.**

---

## 3. Environment Used

| Component | Configuration |
|---|---|
| Operating System | Ubuntu Linux |
| Automation Tool | Ansible |
| Cloud Platform | AWS |
| AWS Region | `us-east-1` |
| Infrastructure | VPC, Subnet, Internet Gateway, Route Table, Security Group, EC2 |
| EC2 State | Running |
| Application | Spring3HibernateApp |
| Application Build Tool | Maven |
| Java Version | JDK 11 |
| Database | MySQL |
| Application Server | Apache Tomcat 7.0.108 |
| Application Port | `8080` |
| Application Package | WAR |
| Deployment Path | `/opt/tomcat/apache-tomcat-7.0.108/webapps/` |

---

## 4. Assignment 3 Folder Structure

The assignment repository is organized as follows:

```text
assignment3/
│
├── inventory/
│   └── hosts.ini
│
├── playbooks/
│   ├── infrastructure.yml
│   └── infrastructure.yml.backup
│
├── screenshots/
│   ├── playbook-execution-part-1.png
│   └── playbook-execution-part-2.png
│
└── README.md
```

### Directory purpose

### `inventory/`

Contains the Ansible inventory used to define the target hosts.

```text
inventory/
└── hosts.ini
```

The inventory identifies the application server that Ansible needs to configure.

### `playbooks/`

Contains the Ansible automation code.

```text
playbooks/
└── infrastructure.yml
```

The `infrastructure.yml` file contains the automation workflow for this assignment.

A backup of the playbook is also maintained:

```text
infrastructure.yml.backup
```

### `screenshots/`

Contains the execution evidence used in this README.

The complete playbook execution output is long, so the terminal evidence is divided into two parts:

```text
screenshots/
├── playbook-execution-part-1.png
└── playbook-execution-part-2.png
```

The screenshots are stored inside the repository so that they can be rendered from the README after the project is pushed to GitHub.

---

# 5. Ansible Playbook Structure

The playbook contains **two Ansible Plays**.

### Play 1 — AWS Infrastructure

```yaml
- name: Assignment 3 AWS Infrastructure
  hosts: localhost
  connection: local
  gather_facts: false
```

### Play 2 — Application Setup

```yaml
- name: Assignment 3 Application Setup
  hosts: application
  become: true
  gather_facts: true
```

The first play operates locally and communicates with AWS through the AWS Ansible collection.

The second play connects to the EC2 application server and performs operating-system, software, deployment, and verification tasks.

---


## 5.1 Actual `infrastructure.yml` Playbook Used

The following is the **actual Ansible playbook used for the final Assignment 3 execution**. It is included here before the step-by-step explanation so that a reviewer or an IT student can first see the complete automation source and then understand what each section does.

```yaml
---
- name: Assignment 3 AWS Infrastructure
  hosts: localhost
  connection: local
  gather_facts: false

  tasks:

    - name: Create Assignment 3 VPC
      amazon.aws.ec2_vpc_net:
        name: devopsninja-assignment3
        cidr_block: 10.0.0.0/17
        region: "{{ aws_region }}"
        state: present
        tags:
          Name: devopsninja-assignment3
          Phase: Abhyarthi
          Assignment: "3"
      register: vpc_result

    - name: Create application subnet
      amazon.aws.ec2_vpc_subnet:
        vpc_id: "{{ vpc_result.vpc.id }}"
        cidr: 10.0.0.0/24
        az: us-east-1a
        region: "{{ aws_region }}"
        state: present
        tags:
          Name: assignment3-app-subnet
          Phase: Abhyarthi
          Assignment: "3"
      register: subnet_result

    - name: Create Internet Gateway
      amazon.aws.ec2_vpc_igw:
        vpc_id: "{{ vpc_result.vpc.id }}"
        region: "{{ aws_region }}"
        state: present
        tags:
          Name: assignment3-igw
          Phase: Abhyarthi
          Assignment: "3"
      register: igw_result

    - name: Create public route table
      amazon.aws.ec2_vpc_route_table:
        vpc_id: "{{ vpc_result.vpc.id }}"
        region: "{{ aws_region }}"
        state: present
        subnets:
          - "{{ subnet_result.subnet.id }}"
        routes:
          - dest: 0.0.0.0/0
            gateway_id: "{{ igw_result.gateway_id }}"
        tags:
          Name: assignment3-public-rt
          Phase: Abhyarthi
          Assignment: "3"
      register: route_result

    - name: Create Assignment 3 security group
      amazon.aws.ec2_security_group:
        name: assignment3-sg
        description: Assignment 3 application security group
        vpc_id: "{{ vpc_result.vpc.id }}"
        region: "{{ aws_region }}"
        state: present
        rules:
          - proto: tcp
            ports: 22
            cidr_ip: 0.0.0.0/0
            rule_desc: SSH access
          - proto: tcp
            ports: 8080
            cidr_ip: 0.0.0.0/0
            rule_desc: Tomcat application access
        tags:
          Name: assignment3-sg
          Phase: Abhyarthi
          Assignment: "3"
      register: sg_result

    - name: Display security group result
      ansible.builtin.debug:
        msg:
          - "Security Group : {{ sg_result.group_id }}"
          - "SSH Port       : 22"
          - "Tomcat Port    : 8080"
          - "STATUS         : Security group created/present"

    - name: Launch Assignment 3 EC2 instance
      amazon.aws.ec2_instance:
        name: assignment3-application
        key_name: "{{ aws_key_name }}"
        instance_type: "{{ aws_instance_type }}"
        image_id: "{{ aws_ami_id }}"
        region: "{{ aws_region }}"
        vpc_subnet_id: "{{ subnet_result.subnet.id }}"
        security_group: "{{ sg_result.group_id }}"
        network:
          assign_public_ip: true
        wait: true
        state: running
        tags:
          Name: assignment3-application
          Phase: Abhyarthi
          Assignment: "3"
      register: ec2_result

    - name: Display EC2 creation result
      ansible.builtin.debug:
        msg:
          - "Instance ID : {{ ec2_result.instances[0].instance_id }}"
          - "State       : {{ ec2_result.instances[0].state.name }}"
          - "Private IP  : {{ ec2_result.instances[0].private_ip_address }}"
          - "Public IP   : {{ ec2_result.instances[0].public_ip_address }}"


- name: Assignment 3 Application Setup
  hosts: application
  become: true
  gather_facts: true

  tasks:

    - name: Install MySQL server
      ansible.builtin.apt:
        name: mysql-server
        state: present
        update_cache: true

    - name: Ensure MySQL service is running
      ansible.builtin.service:
        name: mysql
        state: started
        enabled: true

    - name: Install JDK 11
      ansible.builtin.apt:
        name: openjdk-11-jdk
        state: present
        update_cache: true

    - name: Build Spring3HibernateApp WAR with Maven
      ansible.builtin.command:
        cmd: mvn clean package
        chdir: "{{ playbook_dir }}/../spring3hibernate"
      delegate_to: localhost
      become: false

    - name: Verify generated WAR
      ansible.builtin.stat:
        path: "{{ playbook_dir }}/../spring3hibernate/target/Spring3HibernateApp.war"
      register: war_file
      delegate_to: localhost
      become: false

    - name: Fail if WAR file was not generated
      ansible.builtin.fail:
        msg: "Spring3HibernateApp WAR file was not generated."
      when: not war_file.stat.exists

    - name: Download Apache Tomcat 7
      ansible.builtin.get_url:
        url: https://archive.apache.org/dist/tomcat/tomcat-7/v7.0.108/bin/apache-tomcat-7.0.108.tar.gz
        dest: /tmp/apache-tomcat-7.0.108.tar.gz
        mode: '0644'

    - name: Create Tomcat parent directory
      ansible.builtin.file:
        path: /opt/tomcat
        state: directory
        mode: '0755'

    - name: Extract Apache Tomcat 7
      ansible.builtin.unarchive:
        src: /tmp/apache-tomcat-7.0.108.tar.gz
        dest: /opt/tomcat
        remote_src: true

    - name: Create Tomcat systemd service
      ansible.builtin.copy:
        dest: /etc/systemd/system/tomcat.service
        mode: '0644'
        content: |
          [Unit]
          Description=Apache Tomcat 7
          After=network.target

          [Service]
          Type=forking
          Environment=JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
          Environment=CATALINA_HOME=/opt/tomcat/apache-tomcat-7.0.108
          Environment=CATALINA_BASE=/opt/tomcat/apache-tomcat-7.0.108
          ExecStart=/opt/tomcat/apache-tomcat-7.0.108/bin/startup.sh
          ExecStop=/opt/tomcat/apache-tomcat-7.0.108/bin/shutdown.sh
          Restart=on-failure

          [Install]
          WantedBy=multi-user.target

    - name: Reload systemd daemon
      ansible.builtin.systemd:
        daemon_reload: true

    - name: Deploy Spring3HibernateApp WAR
      ansible.builtin.copy:
        src: "{{ playbook_dir }}/../spring3hibernate/target/Spring3HibernateApp.war"
        dest: /opt/tomcat/apache-tomcat-7.0.108/webapps/Spring3HibernateApp.war
        mode: '0644'

    - name: Restart Tomcat service
      ansible.builtin.service:
        name: tomcat
        state: restarted
        enabled: true

    - name: Verify Tomcat service is active
      ansible.builtin.command:
        cmd: systemctl is-active tomcat
      register: tomcat_status
      changed_when: false

    - name: Verify Tomcat port 8080
      ansible.builtin.wait_for:
        port: 8080
        host: 127.0.0.1
        timeout: 30

    - name: Verify Spring3HibernateApp deployment
      ansible.builtin.uri:
        url: http://127.0.0.1:8080/Spring3HibernateApp/
        status_code: 200
      register: application_response

    - name: Display application verification
      ansible.builtin.debug:
        msg:
          - "Tomcat Status : {{ tomcat_status.stdout }}"
          - "Application HTTP Status : {{ application_response.status }}"
          - "Application URL : http://127.0.0.1:8080/Spring3HibernateApp/"
```

### How to read this playbook

The YAML above is the **source of the automation**. The later sections of this README explain the same workflow task-by-task.

A useful way to understand the execution order is:

```text
AWS Infrastructure
      ↓
VPC
      ↓
Subnet
      ↓
Internet Gateway
      ↓
Route Table
      ↓
Security Group
      ↓
EC2 Instance
      ↓
Application Server Configuration
      ↓
MySQL
      ↓
JDK 11
      ↓
Maven WAR Build
      ↓
WAR Verification
      ↓
Tomcat 7
      ↓
Tomcat systemd Service
      ↓
WAR Deployment
      ↓
Tomcat Restart
      ↓
Service / Port / Application Verification
```

The important Ansible concepts used here are:

- **Play** — a group of tasks applied to a particular set of hosts.
- **Task** — one automation operation.
- **Module** — the Ansible component that performs the operation, such as `apt`, `service`, `copy`, `uri`, or an AWS module.
- **Variable** — reusable values such as `aws_region`, `aws_ami_id`, and `aws_key_name`.
- **`register`** — stores a module's output so a later task can use it.
- **`delegate_to`** — executes a particular task on another host; the Maven build is delegated to the Ansible control machine because the WAR is created from the local Spring3HibernateApp source.
- **`become: true`** — allows the application setup play to perform privileged operating-system operations such as package installation and writing under `/opt` and `/etc`.
- **`state: present` / `started` / `restarted`** — expresses the desired state rather than requiring the user to manually perform the operation.

> **Important:** The code above is shown before the detailed task explanations intentionally. This lets a reviewer inspect the automation source first and then map each task to the explanation and execution evidence below.


# 6. Play 1 — AWS Infrastructure Creation

The first play creates the AWS infrastructure required by the application.

```yaml
- name: Assignment 3 AWS Infrastructure
  hosts: localhost
  connection: local
  gather_facts: false
```

### `hosts: localhost`

This tells Ansible to execute the infrastructure tasks on the local machine.

The local machine communicates with AWS using the AWS Ansible collection and configured AWS credentials.

### `connection: local`

This prevents Ansible from trying to SSH into localhost.

Instead, AWS modules execute locally and communicate with AWS APIs.

### `gather_facts: false`

Operating-system facts are not required for these AWS infrastructure tasks, so fact gathering is disabled.

---

# 7. Create the Assignment 3 VPC

The first infrastructure task creates the VPC.

```yaml
- name: Create Assignment 3 VPC
  amazon.aws.ec2_vpc_net:
    name: devopsninja-assignment3
    cidr_block: 10.0.0.0/17
    region: "{{ aws_region }}"
    state: present
```

### What this task does

The `amazon.aws.ec2_vpc_net` module manages an AWS VPC.

The playbook creates:

```text
VPC Name : devopsninja-assignment3
CIDR     : 10.0.0.0/17
Region   : us-east-1
```

The `state: present` parameter means that the VPC must exist. If it does not already exist, Ansible creates it.

The returned VPC information is stored using:

```yaml
register: vpc_result
```

This allows later tasks to use the VPC ID dynamically.

For example, the subnet task uses:

```yaml
vpc_id: "{{ vpc_result.vpc.id }}"
```

This is an important Ansible concept:

> **The output of one task can be stored in a variable and reused by subsequent tasks.**

---

# 8. Create the Application Subnet

The next task creates the application subnet.

```yaml
- name: Create application subnet
  amazon.aws.ec2_vpc_subnet:
    vpc_id: "{{ vpc_result.vpc.id }}"
    cidr: 10.0.0.0/24
    az: us-east-1a
    region: "{{ aws_region }}"
    state: present
```

The subnet configuration is:

```text
CIDR : 10.0.0.0/24
AZ   : us-east-1a
```

The subnet is created inside the VPC created in the previous task.

The result is stored in:

```yaml
register: subnet_result
```

The subnet ID can then be reused by later infrastructure tasks.

---

# 9. Create the Internet Gateway

The Internet Gateway provides a path between the VPC and the internet.

```yaml
- name: Create Internet Gateway
  amazon.aws.ec2_vpc_igw:
    vpc_id: "{{ vpc_result.vpc.id }}"
    region: "{{ aws_region }}"
    state: present
```

The Internet Gateway is associated with the Assignment 3 VPC.

The resulting gateway information is stored using:

```yaml
register: igw_result
```

Later, the route table task uses the returned gateway ID.

---

# 10. Create the Public Route Table

The route table determines where network traffic from the subnet should be sent.

```yaml
- name: Create public route table
  amazon.aws.ec2_vpc_route_table:
    vpc_id: "{{ vpc_result.vpc.id }}"
    region: "{{ aws_region }}"
    state: present
    subnets:
      - "{{ subnet_result.subnet.id }}"
    routes:
      - dest: 0.0.0.0/0
        gateway_id: "{{ igw_result.gateway_id }}"
```

The important route is:

```text
0.0.0.0/0 → Internet Gateway
```

This is the default route to external networks.

The subnet is also associated with this route table.

Therefore, the network path is:

```text
EC2 Instance
     │
     ▼
Application Subnet
     │
     ▼
Public Route Table
     │
     │ 0.0.0.0/0
     ▼
Internet Gateway
     │
     ▼
Internet
```

---

# 11. Create the Security Group

The Security Group controls inbound traffic to the EC2 instance.

```yaml
- name: Create Assignment 3 security group
  amazon.aws.ec2_security_group:
```

Two inbound TCP ports are configured.

### SSH — Port 22

```yaml
- proto: tcp
  ports: 22
  cidr_ip: 0.0.0.0/0
  rule_desc: SSH access
```

This allows SSH access to the server.

### Tomcat — Port 8080

```yaml
- proto: tcp
  ports: 8080
  cidr_ip: 0.0.0.0/0
  rule_desc: Tomcat application access
```

This allows clients to access the Tomcat application.

The Security Group ID is stored using:

```yaml
register: sg_result
```

The playbook then displays the result using the Ansible `debug` module.

Example execution result:

```text
Security Group : sg-05acba5f38e238eb7
SSH Port       : 22
Tomcat Port    : 8080
STATUS         : Security group created/present
```

---

# 12. Launch the EC2 Instance

After the network and Security Group are ready, the playbook launches the application EC2 instance.

```yaml
- name: Launch Assignment 3 EC2 instance
  amazon.aws.ec2_instance:
```

The instance uses:

```yaml
name: assignment3-application
key_name: "{{ aws_key_name }}"
instance_type: "{{ aws_instance_type }}"
image_id: "{{ aws_ami_id }}"
```

The instance is placed in the previously created subnet:

```yaml
vpc_subnet_id: "{{ subnet_result.subnet.id }}"
```

The Security Group created earlier is attached:

```yaml
security_group: "{{ sg_result.group_id }}"
```

A public IP address is requested:

```yaml
network:
  assign_public_ip: true
```

The required state is:

```yaml
state: running
```

The result is stored with:

```yaml
register: ec2_result
```

The playbook then displays the Instance ID, state, private IP, and public IP.

The actual execution produced:

```text
Instance ID : i-072a8c9c85a415a7f
State       : running
Private IP  : 10.0.0.172
Public IP   : 44.198.192.107
```

---

# 13. Play 2 — Application Setup

After the EC2 instance becomes available, Ansible starts the second play.

```yaml
- name: Assignment 3 Application Setup
  hosts: application
  become: true
  gather_facts: true
```

This play targets the `application` host defined in the inventory.

### `become: true`

Many installation and system-management operations require root privileges.

`become: true` allows Ansible to perform those tasks with elevated privileges.

### `gather_facts: true`

Ansible gathers information about the target EC2 system. These facts can be useful when performing operating-system and configuration tasks.

---

# 14. Install MySQL

The first application setup task installs MySQL.

```yaml
- name: Install MySQL server
  ansible.builtin.apt:
    name: mysql-server
    state: present
    update_cache: true
```

The `apt` module manages Debian/Ubuntu packages.

### Important parameters

```text
name: mysql-server
```

Specifies the package to install.

```text
state: present
```

Ensures that the package is installed.

```text
update_cache: true
```

Updates the package repository information before installation.

---

# 15. Ensure MySQL Service Is Running

The playbook explicitly ensures that MySQL is running.

```yaml
- name: Ensure MySQL service is running
  ansible.builtin.service:
    name: mysql
    state: started
    enabled: true
```

### `state: started`

Ensures that MySQL is currently running.

### `enabled: true`

Ensures that MySQL starts automatically when the operating system boots.

This is better than only installing the package because the desired service state is explicitly managed by Ansible.

---

# 16. Install JDK 11

The Spring3HibernateApp environment requires Java, so JDK 11 is installed.

```yaml
- name: Install JDK 11
  ansible.builtin.apt:
    name: openjdk-11-jdk
    state: present
    update_cache: true
```

The package installed is:

```text
openjdk-11-jdk
```

This provides the Java Development Kit required for building and running the Java application.

---

# 17. Build Spring3HibernateApp WAR Using Maven

The playbook builds the Spring3HibernateApp application using Maven.

The application source is:

```text
Spring3HibernateApp
```

Maven packages the Java web application as a **WAR file**.

WAR means:

> **Web Application Archive**

A WAR file is the deployment package used by Java web/application servers such as Apache Tomcat.

The build is executed as part of the Ansible workflow rather than requiring a separate manual build step.

---

# 18. Verify the Generated WAR

After Maven completes the build, the playbook verifies that the expected WAR file exists.

This provides a validation point between the build and deployment stages.

If the WAR is not generated, the playbook is designed to prevent the deployment workflow from proceeding with a missing application artifact.

This is an important automation practice:

> **Validate an important output before using it in the next stage of the deployment.**

---

# 19. Install Apache Tomcat 7

The playbook downloads and installs Apache Tomcat `7.0.108`.

The assignment specifies the deployment location:

```text
/opt/tomcat/apache-tomcat-7.0.108/webapps/
```

The playbook therefore creates the required directory structure and extracts the Tomcat archive.

Tomcat acts as the Java application server responsible for running the deployed Spring3HibernateApp WAR.

---

# 20. Create Tomcat Systemd Service

The playbook creates a systemd service definition for Tomcat.

This integrates Tomcat with the Linux service-management system.

After the service is created, Tomcat can be managed using standard commands such as:

```text
systemctl start tomcat
systemctl stop tomcat
systemctl restart tomcat
systemctl status tomcat
```

Using a systemd service makes Tomcat easier to manage and allows its state to be verified by Ansible.

---

# 21. Reload Systemd

After creating the Tomcat service definition, systemd needs to reload its configuration.

The playbook therefore performs a systemd daemon reload.

This makes systemd aware of the newly created Tomcat service definition before the service is started or restarted.

---

# 22. Deploy the WAR File

The generated Spring3HibernateApp WAR file is copied to:

```text
/opt/tomcat/apache-tomcat-7.0.108/webapps/
```

This is the deployment directory specified by the assignment.

Once the WAR is placed in Tomcat's `webapps` directory, Tomcat can deploy the application.

The expected application context is:

```text
/Spring3HibernateApp/
```

---

# 23. Restart Tomcat

After deploying the WAR, the playbook restarts the Tomcat service.

This ensures that the application server reloads the deployed application and makes it available for requests.

The restart is performed by Ansible rather than manually.

---

# 24. Verify Tomcat Service

The playbook verifies that the Tomcat service is active.

The expected state is:

```text
Tomcat Status : active
```

This confirms that the application server successfully started.

---

# 25. Verify Tomcat Port 8080

The playbook also verifies that Tomcat is listening on port:

```text
8080
```

Port `8080` is the application port configured for Tomcat and exposed through the AWS Security Group.

The traffic path is:

```text
Client
   │
   │ TCP 8080
   ▼
AWS Security Group
   │
   ▼
EC2 Instance
   │
   ▼
Tomcat
   │
   ▼
Spring3HibernateApp
```

---

# 26. Verify Spring3HibernateApp Deployment

The final application verification checks whether the deployed application responds successfully.

The playbook verifies:

```text
http://127.0.0.1:8080/Spring3HibernateApp/
```

The actual execution produced:

```text
Tomcat Status : active
Application HTTP Status : 200
Application URL : http://127.0.0.1:8080/Spring3HibernateApp/
```

An HTTP status of:

```text
200
```

confirms that the application endpoint responded successfully.

---

# 27. Final Ansible Execution Result

The complete playbook execution finished successfully.

The final Ansible recap was:

```text
44.198.192.107 : ok=17   changed=3   unreachable=0   failed=0   skipped=1
localhost       : ok=8    changed=0   unreachable=0   failed=0   skipped=0
```

The most important values are:

```text
failed=0
unreachable=0
```

This confirms that the playbook completed without task failures or host connectivity failures.

One task was skipped because the WAR-file failure condition was not triggered; this is expected because the WAR was successfully generated.

---

# 28. Execution Evidence

The complete playbook execution output is long, so the terminal evidence has been divided into two parts. These two screenshots together represent the **single complete playbook execution evidence** for Assignment 3.

### Playbook Execution — Part 1

This screenshot shows the first portion of the complete Ansible playbook execution, including AWS infrastructure creation and the beginning of the application setup.

![Playbook Execution — Part 1](screenshots/playbook-execution-part-1.png)

**Screenshot Path:** `screenshots/playbook-execution-part-1.png`

---

### Playbook Execution — Part 2

This screenshot shows the remaining portion of the complete Ansible playbook execution, including application deployment, Tomcat restart, application verification, and the final successful play recap.

![Playbook Execution — Part 2](screenshots/playbook-execution-part-2.png)

**Screenshot Path:** `screenshots/playbook-execution-part-2.png`

---

### Spring3HibernateApp Website Verification

The deployed Spring3HibernateApp was also verified through the application website after the Ansible playbook completed successfully.

![Spring3HibernateApp Website Verification](screenshots/website-check.png)

**Screenshot Path:** `screenshots/website-check.png`

> **Screenshot note:** All execution and verification screenshots are stored inside the `screenshots/` directory of this repository. Relative Markdown paths are intentionally used so that the images render correctly when this README is viewed on GitHub. The filenames above match the corresponding files in the repository exactly.

# 29. Assignment Completion Summary

| Requirement | Status |
|---|---|
| AWS VPC creation | ✅ Completed |
| Application subnet creation | ✅ Completed |
| Internet Gateway | ✅ Completed |
| Public route table | ✅ Completed |
| Security Group | ✅ Completed |
| EC2 instance | ✅ Completed |
| MySQL installation | ✅ Completed |
| MySQL service | ✅ Completed |
| JDK 11 installation | ✅ Completed |
| Maven WAR build | ✅ Completed |
| WAR verification | ✅ Completed |
| Apache Tomcat 7 installation | ✅ Completed |
| Tomcat directory setup | ✅ Completed |
| Tomcat systemd service | ✅ Completed |
| WAR deployment | ✅ Completed |
| Tomcat restart | ✅ Completed |
| Tomcat service verification | ✅ Completed |
| Port 8080 verification | ✅ Completed |
| Spring3HibernateApp verification | ✅ Completed |
| HTTP 200 response | ✅ Verified |

---

# 30. Final Architecture

The final environment created by the playbook can be represented as:

```text
AWS
│
└── VPC: devopsninja-assignment3
    │
    ├── Internet Gateway
    │
    ├── Public Route Table
    │       └── 0.0.0.0/0 → Internet Gateway
    │
    └── Subnet: 10.0.0.0/24
            │
            └── EC2: assignment3-application
                    │
                    ├── MySQL
                    │
                    ├── JDK 11
                    │
                    └── Apache Tomcat 7.0.108
                            │
                            └── Spring3HibernateApp
                                │
                                └── HTTP 200
```

---

# 31. Final Result

Assignment 3 demonstrates an end-to-end **Infrastructure + Configuration + Application Deployment** workflow using Ansible.

The same playbook is responsible for:

- Creating AWS infrastructure
- Configuring network components
- Creating the Security Group
- Launching the EC2 instance
- Installing MySQL
- Installing JDK 11
- Building the application WAR using Maven
- Installing Apache Tomcat
- Configuring Tomcat as a systemd service
- Deploying the WAR
- Restarting Tomcat
- Verifying Tomcat
- Verifying port `8080`
- Verifying Spring3HibernateApp
- Confirming an HTTP `200` response

The final execution completed with:

```text
failed=0
unreachable=0
```

and the application verification returned:

```text
Application HTTP Status : 200
```

Therefore, the Assignment 3 automation workflow was successfully executed and verified.
