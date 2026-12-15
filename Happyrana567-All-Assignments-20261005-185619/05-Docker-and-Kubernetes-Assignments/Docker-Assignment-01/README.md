# Docker Assignment 1 - Website Hosting and Directory Permissions

This assignment hosts a static website using an Nginx container and manages directory permissions in a separate Ubuntu container.

**Name:** Happy  
**Buddy:** Divyam  
**Team:** DevOps Titans

## Assignment Overview

- Host a website using the domain format `<name>.<team-name>.com`.
- Show Happy from 10 AM to 12 PM.
- Show Divyam from 4 PM to 6 PM.
- Keep the website unavailable outside these hours.
- Create `Data/Ninjas/{Mohan,Uma,Shikha,Mayank}` inside a new container.
- Allow Mohan to write only in his own Ninja directory and read the other users' directories.

## Technologies Used

- Docker
- Nginx
- Ubuntu 22.04
- Bash scripting
- Cron
- Linux users, ownership and permissions

## Assignment Structure

```text
assignment1/
├── README.md
├── part1/
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── schedule.sh
│   ├── cron.txt
│   ├── website/
│   │   ├── happy.html
│   │   └── divyam.html
│   └── html/
│       └── index.html
├── part2/
│   └── Dockerfile
├── logs/
│   ├── build.log
│   ├── crontab-before.txt
│   └── schedule.log
└── screenshots/
    ├── 01-docker-domain-setup.png
    ├── 02-happy-browser-manual-preview.png
    ├── 03-divyam-browser-manual-preview.png
    ├── 04-cron-outside-hours-stopped.png
    ├── 05-ninjas-users-permissions.png
    ├── 06-mohan-write-own-read-others.png
    └── 07-mohan-denied-other-writes.png
```

## Features Implemented

### Static Website Hosting

The `assignment1-website` container uses Nginx to serve `part1/html/index.html`.

The local hostname is mapped in `/etc/hosts`:

```text
127.0.0.1 happy.devops-titans.com
```

Website URL: [http://happy.devops-titans.com:8091/](http://happy.devops-titans.com:8091/)

Port 8091 is used because port 80 was already occupied. The container port is 80, and the host port is bound to `127.0.0.1` for access on this laptop.

### Website Schedule

`part1/schedule.sh` checks the current hour in the Asia/Kolkata timezone:

| Time | Action |
| --- | --- |
| 10:00 AM to before 12:00 PM | Copy Happy's page to `index.html` and start the website container |
| 4:00 PM to before 6:00 PM | Copy Divyam's page to `index.html` and start the website container |
| Outside these hours | Stop the website container |

Cron runs the script every minute and on reboot. When the container is stopped, the browser cannot connect to the website.

The script uses `sg docker` because this login session had not picked up Docker group membership.

### User and Directory Permissions

The container is named `Mohan` and runs as user `Mohan`.

```text
/Data/Ninjas/
├── Mohan/
├── Uma/
├── Shikha/
└── Mayank/
```

Each folder belongs to its corresponding user and group.

- Directories use permission `755`: the owner can write; other users can list and access them.
- Sample files use permission `644`: the owner can write; other users can read.
- The parent directories belong to root.

Within `/Data/Ninjas`, Mohan can create files in `Mohan/`, read files in the other three folders, and cannot create or modify files in those folders.

## How to Run

Ensure Docker and cron are running, the local domain mapping exists, and the user belongs to the Docker group.

The following creation commands are for a fresh setup. On the implemented laptop, both containers already exist; use the schedule script rather than creating them again.

### Part 1 - Website

```bash
cd /home/happy123/devops/Docker_35/assignment1
sg docker -c 'docker build -t assignment1-website ./part1'
```

Create the website container:

```bash
sg docker -c 'docker create --name assignment1-website -p 127.0.0.1:8091:80 -v /home/happy123/devops/Docker_35/assignment1/part1/html:/usr/share/nginx/html:ro assignment1-website'
```

Run the schedule script:

```bash
./part1/schedule.sh
```

The cron entries are stored in `part1/cron.txt`. They were appended to the user's existing crontab while preserving its previous contents. Check the installed entries:

```bash
crontab -l
```

The existing crontab was saved in `logs/crontab-before.txt`. Scheduled execution output is written to `logs/schedule.log`.

### Part 2 - Ninja Container

```bash
sg docker -c 'docker build -t assignment1-ninjas ./part2'
sg docker -c 'docker run -d --name Mohan assignment1-ninjas'
```

Enter the existing container as Mohan:

```bash
sg docker -c 'docker exec -it Mohan bash'
```

Run these commands inside the container:

```bash
whoami
ls -ld /Data/Ninjas/*
echo Hello > Mohan/test.txt
cat Mohan/test.txt
cat Uma/file.txt
cat Shikha/file.txt
cat Mayank/file.txt
```

The following commands must fail with permission errors:

```bash
touch Uma/test.txt
touch Shikha/test.txt
touch Mayank/test.txt
echo test >> Uma/file.txt
echo test >> Shikha/file.txt
echo test >> Mayank/file.txt
```

Use `exit` to return to the host terminal.

## Screenshot Evidence

Seven screenshots were captured directly from the terminal and Chrome browser and inspected before linking them here.

Happy and Divyam browser screenshots are **manual page previews** captured outside the allowed hours. They confirm the pages and local domain, not live execution of the future time intervals. After the previews, the real-time schedule script stopped the website. Cron execution was also confirmed in `logs/schedule.log`.

| Screenshot | Requirement evidenced |
| --- | --- |
| [01 - Docker and domain setup](screenshots/01-docker-domain-setup.png) | Images, containers, hostname mapping and Nginx configuration |
| [02 - Happy browser preview](screenshots/02-happy-browser-manual-preview.png) | Happy's static page at the local team domain; manual preview |
| [03 - Divyam browser preview](screenshots/03-divyam-browser-manual-preview.png) | Divyam's static page at the local team domain; manual preview |
| [04 - Cron and outside-hours stop](screenshots/04-cron-outside-hours-stopped.png) | Installed cron entries, actual-time script execution, stopped container and connection refused |
| [05 - Ninja users and permissions](screenshots/05-ninjas-users-permissions.png) | Mohan user, all four directories, ownership and permission modes |
| [06 - Allowed write and read](screenshots/06-mohan-write-own-read-others.png) | Writing in Mohan's folder and reading files in all three other folders |
| [07 - Denied writes](screenshots/07-mohan-denied-other-writes.png) | File creation and existing-file writes denied in the other folders; their files remain readable |

No repository push has been performed.
