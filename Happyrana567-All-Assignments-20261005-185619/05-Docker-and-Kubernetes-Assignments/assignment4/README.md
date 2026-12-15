# Docker Assignment 4 - OT-Microservices with Docker Compose

This assignment runs the OT-Microservices application using Docker Compose. Application images contain the runnable code, while a small configuration bundle allows the application to run after the cloned source is deleted.

## Assignment Overview

The setup covers:
- Cloning and building the OT-Microservices application
- Running Employee, Salary, Attendance, Frontend, MySQL, Elasticsearch and an Nginx webserver
- Deleting the cloned source and recreating application containers from images
- Preparing an image bundle for running without cloning source
- Running two replicas each of Employee, Salary and Attendance
- Running only Attendance and MySQL as the bonus task

## Technologies Used

- Docker Engine and Docker Compose
- Python/Flask, Go, Java/Spring Boot and React
- MySQL 8.4 and Elasticsearch 8.4.3
- Nginx, Bash and Python validation scripts
- Git

## Assignment Structure

```text
assignment4/
├── build/                  # Dockerfiles for the five application images
├── buddy/
│   ├── compose.yaml
│   ├── config/
│   ├── scripts/start.sh
│   ├── run.sh
│   ├── images.sha256
│   └── images.tar.gz       # Local transfer archive; excluded from Git
├── config/
│   ├── attendance.yaml
│   ├── employee.yaml
│   └── nginx.conf
├── logs/
├── screenshots/
├── scripts/
│   ├── bonus.sh
│   ├── build.sh
│   ├── check-failover.py
│   ├── export-images.sh
│   ├── start.sh
│   └── validate.py
├── compose.build.yaml
├── compose.yaml
├── source-revision.txt
└── README.md
```

The temporary `source/` directory was deleted after building the images and obtaining approval. It is not needed for normal startup.

## Features Managed by the Setup

### Application Setup

Source: [OT-Microservices](https://github.com/opstree/OT-Microservices), revision `4daa9235879348d93b489280b0c365f413dc98cf`.

The runtime Compose file uses images without build contexts or source-code mounts. Configuration files are supplied through Compose configs. MySQL and Elasticsearch use named volumes. The webserver routes `/employee/`, `/salary/` and `/attendance/` to their APIs and other paths to the frontend.

The application is available at `http://127.0.0.1:8300`. Only the webserver publishes a host port. Database credentials in the configuration are disposable local lab values.

### Run After Source Deletion

After the initial run, `source/` was deleted. All five application services were recreated using `compose.yaml`, while database containers and volumes were preserved. Employee and Attendance writes, database reads, Salary reads and frontend routes passed again.

Evidence: [Source deleted and fresh run validated](screenshots/05-source-deleted-fresh-run.jpg).

### Run Without Cloning on Another System

The local `buddy/` directory contains configuration, startup scripts and a compressed Docker image archive. Transfer the complete directory to another Linux amd64 Docker host, then run:

```bash
cd buddy
./run.sh
```

The script verifies the checksum, imports the images and starts the application. No Git clone or application build is needed. The image archive is too large for normal Git storage and is deliberately excluded from this repository; it must be transferred separately. The images have not been published to Docker Hub.

**Verification scope:** the application was demonstrated on this system, including a fresh run without source. A run on the buddy's physical system was not performed or claimed, as agreed for this submission.

### API Replica Availability

Employee, Salary and Attendance each have two replicas. Nginx distributes requests across their container addresses and retries failed upstream connections. Health checks and restart policies are configured.

The failover test stopped one replica of each API. All three API endpoints returned HTTP 200 in five rounds, and the stopped replicas were restarted afterward.

This demonstrates API container failover on one machine. The Docker host, webserver and databases remain single points of failure. After changing replica count or recreating API containers, restart the webserver so Nginx resolves the current container addresses.

Evidence: [Two replicas and built images](screenshots/01-build-and-replicas.jpg), [Failover test](screenshots/04-replica-failover.jpg).

### Attendance and MySQL Only

The bonus command explicitly selects two services and uses a separate Compose project:

```bash
./scripts/bonus.sh
```

It starts exactly one Attendance container and one MySQL container under `ot-attendance-only`. Attendance's health endpoint confirms its MySQL connection.

Evidence: [Attendance and MySQL only](screenshots/06-attendance-mysql-only.jpg).

### Application Validation and Compatibility Fixes

The validation script creates demo data, confirms it through reads, checks Salary against the same Elasticsearch employee record, and checks frontend routes. Demo records use `example.com` addresses.

The Attendance image enables MySQL autocommit because the upstream insert handler does not commit its transaction. Service DNS replaces hard-coded database IP addresses. Nginx preserves a valid Host header for Spring Boot, and the frontend listens on IPv4 and IPv6. The upstream application source is otherwise retained in the built images.

Evidence: [Application API validation](screenshots/03-api-validation.jpg), [Employee browser view](screenshots/02-employee-browser.jpg).

### How to Run

Ensure Docker Engine and Docker Compose are installed and running, and port `8300` is free.

For images already built or imported:

```bash
cd assignment4
./scripts/start.sh
python3 scripts/validate.py
```

To rebuild from the recorded upstream revision when `source/` is absent:

```bash
git clone https://github.com/opstree/OT-Microservices.git source
git -C source checkout 4daa9235879348d93b489280b0c365f413dc98cf
./scripts/build.sh
./scripts/start.sh
```

To repeat the failover check or prepare the transfer archive:

```bash
python3 scripts/check-failover.py
./scripts/export-images.sh
```

To pause the application without deleting containers or data:

```bash
docker compose stop
docker compose -p ot-attendance-only stop
```

The Compose stacks were paused while the Kubernetes assignment was tested to reduce memory usage. Use `./scripts/start.sh` to start the full Compose application again.

## Screenshot Evidence

Six screenshots were captured and visually inspected. Command evidence screenshots show captured command output rendered in a browser report; the Employee screenshot shows the actual application UI. The original validation output is retained under `logs/`.

| Screenshot | Requirement demonstrated |
| --- | --- |
| [01 - Build and replicas](screenshots/01-build-and-replicas.jpg) | Built images, all services running and two replicas per API |
| [02 - Employee browser](screenshots/02-employee-browser.jpg) | Frontend displays data from the Employee API |
| [03 - API validation](screenshots/03-api-validation.jpg) | Employee, Salary, Attendance, databases and frontend route checks |
| [04 - Replica failover](screenshots/04-replica-failover.jpg) | All three APIs remain available with one replica each stopped |
| [05 - Source-independent run](screenshots/05-source-deleted-fresh-run.jpg) | Fresh application containers and successful writes/reads after source deletion |
| [06 - Bonus](screenshots/06-attendance-mysql-only.jpg) | Only Attendance and MySQL running in the bonus project |
