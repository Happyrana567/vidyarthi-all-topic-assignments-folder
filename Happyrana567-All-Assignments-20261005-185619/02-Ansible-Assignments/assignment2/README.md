## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Ansible Assignment 2

## 1. Assignment Overview

This assignment deploys a multi-node web-serving environment using Ansible.

The environment contains more than two managed servers. Nginx is installed on all managed servers and listens on port 80. Apache is installed as the backend web server and listens only on `127.0.0.1:8080`. Nginx acts as a reverse proxy and forwards requests to Apache.

The team has two members: Tanya and Heena. Two websites are created and served through the team domain. Tanya's website is displayed for one two-hour period, followed by Heena's website for the next two-hour period.

All worker nodes are updated one at a time using the sequential execution wrapper.

## 2. Assignment Requirements

1. Install Nginx on more than two servers.
2. Ensure that Nginx logs do not consume more than 1 GB of disk space on a node.
3. Create one website for each team member.
4. Display Tanya's content for the first two hours.
5. Display Heena's content for the next two hours.
6. Install Apache.
7. Configure Nginx as a reverse proxy to Apache.
8. Execute changes one worker node at a time.
9. Verify every major step and record terminal screenshots below the corresponding step.

## 3. Environment

| Item | Value |
|---|---|
| Managed nodes | `control_node_1`, `control_node_2`, `control_node_3` |
| Frontend | Nginx |
| Backend | Apache |
| Nginx listener | `0.0.0.0:80` |
| Apache listener | `127.0.0.1:8080` |
| Websites | Tanya and Heena |
| Deployment method | Sequential Ansible execution |

## 4. Architecture

```text
Client
  |
  | HTTP request to <team>.opstree.com:80
  v
Nginx reverse proxy
  |
  | Proxy request to 127.0.0.1:8080
  v
Apache backend
  |
  +--> Active Tanya or Heena website
```

Nginx is the public-facing service. Apache is the internal backend. This avoids a port conflict because only Nginx uses port 80.

## 5. Repository Structure

```text
assignment2/
├── README.md
├── files/
│   ├── apache-ports.conf
│   ├── apache-team-assignment2.conf
│   ├── heena-index.html
│   ├── nginx-assignment2-logrotate
│   ├── nginx-team-assignment2.conf
│   ├── rotate-team-site.sh
│   └── tanya-index.html
├── scripts/
│   └── run_one_by_one.sh
└── screenshots/
    └── Verification screenshots are added during execution
```

## 6. File Purposes

- `apache-ports.conf`: Makes Apache listen on `127.0.0.1:8080`.
- `apache-team-assignment2.conf`: Defines the Apache team virtual host.
- `nginx-team-assignment2.conf`: Defines the Nginx reverse proxy.
- `tanya-index.html`: Tanya website content.
- `heena-index.html`: Heena website content.
- `rotate-team-site.sh`: Switches the active Apache website and reloads Apache.
- `nginx-assignment2-logrotate`: Controls Nginx log rotation and retention.
- `run_one_by_one.sh`: Processes managed nodes sequentially.

## 7. Verification Format

Every implementation step follows this format:

1. Purpose of the step.
2. Exact command executed.
3. Expected result.
4. Actual result.
5. Screenshot-of the successful terminal output.

After running each command, verify the output before moving to the next step.

---

## 8. Actual Implementation Steps

### Step 1: Enter the assignment directory

#### Purpose

Move to the Ansible assignment directory before running commands.

#### Command

```bash
cd ~/devops/ansible/Ansible_35
pwd
```


#### Screenshot

![Screenshot-1](screenshots/Screenshot-1.png)



---

### Step 2: Verify the inventory

#### Purpose

Confirm that more than two managed servers are defined in the inventory.

#### Command

```bash
cat hosts
```

#### Expected result

The inventory should contain:

```text
control_node_1
control_node_2
control_node_3
```


#### Screenshot

![Screenshot-2](screenshots/Screenshot-2.png)

---

### Step 3: Test Ansible connectivity

#### Purpose

Verify that Ansible can connect to every managed node.

#### Command

```bash
ansible managed -i hosts -m ping
```

#### Expected result

Every managed node should return `SUCCESS` and `pong`.


#### Screenshot

![Screenshot-3](screenshots/Screenshot-3.png)

---

### Step 4: Install required packages

#### Purpose

Install Nginx, Apache, logrotate, and curl on all managed nodes.

#### Command

```bash
ansible managed -i hosts -b -m apt \
  -a "name=nginx,apache2,logrotate,curl state=present update_cache=yes"
```

If the environment has an APT lock, resolve that infrastructure issue first and rerun the package command. Do not add lock files or private credentials to the repository.

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "dpkg-query -W -f='\${Package} \${Status}\n' nginx apache2 logrotate curl"
```


#### Screenshot

![Screenshot-4](screenshots/Screenshot-4.png)

---

### Step 5: Create Tanya and Heena directories

#### Purpose

Create the document-root directories for both team-member websites.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m file \
  -a "path=/var/www/tanya state=directory owner=www-data group=www-data mode=0755"
```

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m file \
  -a "path=/var/www/heena state=directory owner=www-data group=www-data mode=0755"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "stat -c '%U:%G %a %n' /var/www/tanya /var/www/heena"
```


#### Screenshot

![Screenshot-5](screenshots/Screenshot-5.png)

---

### Step 6: Deploy Tanya and Heena website files

#### Purpose

Copy the HTML content to every managed node.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/tanya-index.html dest=/var/www/tanya/index.html owner=www-data group=www-data mode=0644"
```

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/heena-index.html dest=/var/www/heena/index.html owner=www-data group=www-data mode=0644"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "grep -E '<title>|<h1>|Assignment 2' /var/www/tanya/index.html /var/www/heena/index.html"
```


#### Screenshot

![Screenshot-6](screenshots/Screenshot-6.png)

---

### Step 7: Configure Apache to listen on port 8080

#### Purpose

Move Apache away from port 80 so Nginx can use port 80.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/apache-ports.conf dest=/etc/apache2/ports.conf owner=root group=root mode=0644"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "grep -n 'Listen' /etc/apache2/ports.conf"
```



#### Screenshot

![Screenshot-7](screenshots/Screenshot-7.png)

---

### Step 8: Deploy the Apache virtual host

#### Purpose

Configure Apache to serve the active team website.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/apache-team-assignment2.conf dest=/etc/apache2/sites-available/team-assignment2.conf owner=root group=root mode=0644"
```

Enable the team site and disable the default site:

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell \
  -a "a2ensite team-assignment2.conf; a2dissite 000-default.conf || true"
```

#### Verification command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell -a "apache2ctl configtest"
```



#### Screenshot

![Screenshot-8](screenshots/Screenshot-8.png)

---

### Step 9: Deploy the Nginx reverse-proxy configuration

#### Purpose

Make Nginx listen on port 80 and forward requests to Apache on port 8080.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/nginx-team-assignment2.conf dest=/etc/nginx/sites-available/team-assignment2.conf owner=root group=root mode=0644"
```

Enable the site and remove the default Nginx site:

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell \
  -a "ln -sfn /etc/nginx/sites-available/team-assignment2.conf /etc/nginx/sites-enabled/team-assignment2.conf; rm -f /etc/nginx/sites-enabled/default"
```

#### Verification command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell -a "nginx -t"
```



#### Screenshot

![Screenshot-9](screenshots/Screenshot-9.png)

---

### Step 10: Enable and restart Apache and Nginx

#### Purpose

Apply the configurations and make both services start automatically at boot.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m service \
  -a "name=apache2 state=restarted enabled=yes"
```

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m service \
  -a "name=nginx state=restarted enabled=yes"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "systemctl is-active apache2 nginx; systemctl is-enabled apache2 nginx"
```


#### Screenshot

![Screenshot-10](screenshots/Screenshot-10.png)

---

### Step 11: Verify ports and reverse proxy response

#### Purpose

Prove that Nginx owns port 80, Apache owns port 8080, and the request through Nginx reaches Apache.

#### Command

```bash
ansible managed -i hosts -b -m shell \
  -a "echo === \$(hostname) ===; ss -lntp | grep -E ':80|:8080'; curl -s http://127.0.0.1 | grep -E 'Tanya|Heena'"
```



#### Screenshot

![Screenshot-11](screenshots/Screenshot-11.png)

---

### Step 12: Deploy and test the rotation script

#### Purpose

Deploy the script that changes the active website and reloads Apache safely.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/rotate-team-site.sh dest=/usr/local/sbin/rotate-team-site.sh owner=root group=root mode=0755"
```

Initialize the state and execute the script:

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell \
  -a "mkdir -p /var/lib/team-site; echo heena > /var/lib/team-site/current; /usr/local/sbin/rotate-team-site.sh"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "stat -c '%U:%G %a %n' /usr/local/sbin/rotate-team-site.sh; cat /var/lib/team-site/current; apache2ctl configtest"
```


#### Screenshot

![Screenshot-12](screenshots/Screenshot-12.png)

---

### Step 13: Run the temporary one-minute rotation test

#### Purpose

Use a short schedule to verify the rotation behavior without waiting two hours. This is only a temporary test schedule.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m cron \
  -a "name='Rotate team website' minute='*' hour='*' job='/usr/local/sbin/rotate-team-site.sh >> /var/log/rotate-team-site.log 2>&1'"
```

Wait for the cron job:

```bash
sleep 65
```

Verify the displayed website and rotation log:

```bash
ansible managed -i hosts -b -m shell \
  -a "echo === \$(hostname) ===; curl -s http://127.0.0.1 | grep -E 'Tanya|Heena'; cat /var/lib/team-site/current; tail -5 /var/log/rotate-team-site.log"
```



#### Screenshot

![Screenshot-13](screenshots/Screenshot-13.png)

---

### Step 14: Deploy Nginx logrotate policy

#### Purpose

Limit Nginx log retention and control log-directory growth.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m copy \
  -a "src=assignment2/files/nginx-assignment2-logrotate dest=/etc/logrotate.d/nginx-assignment2 owner=root group=root mode=0644"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "cat /etc/logrotate.d/nginx-assignment2; logrotate -d /etc/logrotate.d/nginx-assignment2; du -sh /var/log/nginx"
```


#### Screenshot

![Screenshot-14](screenshots/Screenshot-14.png)

---

### Step 15: Replace the test cron with the final two-hour cron

#### Purpose

Restore the actual assignment schedule after the one-minute test succeeds.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m cron \
  -a "name='Rotate team website' minute='0' hour='*/2' job='/usr/local/sbin/rotate-team-site.sh >> /var/log/rotate-team-site.log 2>&1'"
```

#### Verification command

```bash
ansible managed -i hosts -b -m shell \
  -a "echo === \$(hostname) ===; crontab -l | grep 'Rotate team website'"
```


#### Screenshot

![Screenshot-15](screenshots/Screenshot-15.png)

---

### Step 16: Verify sequential execution

#### Purpose

Confirm that managed nodes were processed one by one.

#### Command

```bash
./assignment2/scripts/run_one_by_one.sh hosts managed \
  -b -m shell \
  -a "echo processed_on=\$(hostname); systemctl is-active nginx apache2"
```


#### Screenshot

![Screenshot-16A](screenshots/Screenshot-16A.png)
![Screenshot-16B](screenshots/Screenshot-16B.png)
![Screenshot-16C](screenshots/Screenshot-16C.png)

---

### Step 17: Final consolidated verification

#### Purpose

Confirm all assignment requirements in one final terminal check.

#### Command

```bash
ansible managed -i hosts -b -m shell -a '
echo "=== HOST: $(hostname) ==="
echo "--- SERVICES ---"
systemctl is-active nginx apache2
echo "--- PORTS ---"
ss -lntp | grep -E ":80|:8080"
echo "--- CONFIGURATION ---"
nginx -t
apache2ctl configtest
echo "--- WEBSITE ---"
curl -s http://127.0.0.1 | grep -E "Tanya|Heena"
echo "--- STATE ---"
cat /var/lib/team-site/current
echo "--- CRON ---"
crontab -l | grep "Rotate team website"
echo "--- LOG USAGE ---"
du -sh /var/log/nginx
'
```


#### Screenshot

![Screenshot-17](screenshots/Screenshot-17.png)

---

## 9. Troubleshooting Record

During initial setup, Apache attempted to use port 80 while Nginx was already using it. This produced historical `Address already in use` messages. The final design resolves the conflict by assigning Apache to `127.0.0.1:8080` and keeping Nginx on port 80.

APT lock and unattended-upgrade commands were temporary package-installation troubleshooting actions. They are not assignment deliverables and should not be committed as assignment files.

Private keys, passwords, tokens, APT lock files, and unrelated system backups must not be committed.

## 10. Scope Audit

Before committing, run:

```bash
git status --short
git diff --check
git diff --stat
git ls-files
```

Only assignment-related files should be committed. Check for sensitive files:

```bash
git ls-files | grep -E '(\.pem$|\.key$|id_rsa|secret|password)' || true
```


## Optional External Validation

The assignment was first verified internally using Ansible, Nginx, Apache, service status, listening ports, and reverse-proxy response checks.

As an additional end-to-end validation, HTTP access was enabled for port 80 in the AWS Security Group associated with the EC2 instances. The public IPv4 addresses were then tested from the control machine using curl with the required `Host` header.

Command used:

```bash
for ip in 100.62.107.171 13.220.182.130 44.223.29.128; do
  echo "=== $ip ==="
  curl --connect-timeout 5 --max-time 10 \
    -sS -o /tmp/team-response \
    -w "HTTP=%{http_code}\n" \
    -H "Host: team.opstree.com" \
    "http://$ip" || true
  [ -f /tmp/team-response ] && grep -E 'Tanya|Heena' /tmp/team-response || true
done
```

Expected result:

```text
HTTP=200
Welcome to Tanya's Website
```

or:

```text
HTTP=200
Welcome to Heena's Website
```

Actual result:

All three EC2 public IP addresses returned HTTP 200 and displayed Heena's website content through the Nginx reverse proxy.

This was an optional external-access validation and was not an additional assignment deliverable.

#### Screenshot


![Screenshot-18](screenshots/Screenshot-18.png)
![Screenshot-19](screenshots/Screenshot-19.png)


## 11. Final Acceptance Criteria

The assignment is complete when:

- More than two managed nodes are configured.
- Nginx is installed, active, enabled, and listening on port 80.
- Apache is installed, active, enabled, and listening on `127.0.0.1:8080`.
- Apache configuration validation returns `Syntax OK`.
- Nginx configuration validation succeeds.
- Nginx forwards requests to Apache.
- Tanya and Heena websites are deployed.
- The rotation script changes the active website.
- The final cron schedule is every two hours.
- Nginx logrotate is deployed and passes a dry run.
- Nginx log usage is verified on every node.
- Worker nodes are processed sequentially.
- Every major step has a successful terminal screenshot below it.
- Only assignment-related files are committed.

## 12. Final Git Commands

After all screenshots and actual results have been added:

```bash
git status
git add assignment2
git diff --cached --check
git diff --cached --stat
git commit -m "Complete Ansible assignment 2 with verification"
git push
git status
```

The final `git status` should show a clean working tree.
