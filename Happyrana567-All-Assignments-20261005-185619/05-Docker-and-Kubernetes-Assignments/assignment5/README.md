# Docker Assignment 5 - OT-Microservices with Kubernetes Pods

This assignment runs the OT-Microservices application as Kubernetes Pods. It demonstrates both separate-pod and shared-pod Attendance/MySQL setups, connects Employee and Salary to Elasticsearch, and serves the frontend through an Nginx webserver.

## Assignment Overview

The setup covers:
- Attendance and MySQL in separate pods
- Attendance and MySQL as two containers in one pod
- An Elasticsearch pod with persistent storage
- Employee and Salary pods connected to Elasticsearch
- Frontend and Webserver pods with application validation

## Technologies Used

- Kubernetes and Minikube with Docker driver
- Pods, Services, ConfigMaps, Namespaces and PersistentVolumeClaims
- Docker images built in [Assignment 4](../assignment4/README.md)
- MySQL 8.4, Elasticsearch 8.4.3 and Nginx
- Bash and Python validation scripts

## Assignment Structure

```text
assignment5/
├── manifests/
│   ├── 00-namespace-config.yaml
│   ├── 01-mysql-attendance.yaml
│   ├── 02-elasticsearch.yaml
│   ├── 03-salary-employee.yaml
│   └── 04-frontend-webserver.yaml
├── option2/
│   └── attendance-mysql.yaml
├── scripts/
│   ├── deploy.sh
│   ├── validate-option2.sh
│   └── validate.py
├── logs/
├── screenshots/
└── README.md
```

## Features Managed by the Setup

### Attendance Setup - Option 1

Namespace: `ot-assignment5`.

MySQL and Attendance run in separate pods. The Attendance configuration uses the `mysql` Service name to connect to MySQL. A PersistentVolumeClaim stores database files, and a readiness probe checks Attendance's database health endpoint.

Validation confirmed both pods were Ready, the MySQL connection was healthy, and an attendance record was stored in the database.

Evidence: [Separate Attendance and MySQL pods](screenshots/01-separate-attendance-mysql.jpg).

### Attendance Setup - Option 2

Namespace: `ot-assignment5-option2`.

The `attendance-mysql` pod contains the application container named `attendance-mysql` and the database container named `mysql`. Containers share the pod network, so Attendance connects to MySQL using `127.0.0.1`. This option has its own database volume and does not replace the main application's Attendance setup.

Validation confirmed `2/2` containers Ready and successful attendance writes and reads through localhost.

Evidence: [Attendance and MySQL in one pod](screenshots/02-same-pod-attendance-mysql.jpg).

### Elasticsearch Setup

Elasticsearch runs as a single-node pod and is exposed internally by the `elasticsearch` Service on port `9200`. A PersistentVolumeClaim holds its data. The Java heap is limited to 256 MB for this local lab.

Validation confirmed green cluster health, no unassigned shards and an employee record in the `employee-management` index.

Evidence: [Elasticsearch pod and data validation](screenshots/03-elasticsearch-green.jpg).

### Employee and Salary Setup

Employee uses a ConfigMap containing `http://elasticsearch:9200`. Salary uses environment variables pointing to the same Service. A Salary init container waits for Elasticsearch and initializes the employee index if it is absent.

The validation created an employee through the Employee API and read the same employee ID and annual package through Salary. Requests from the Attendance pod also verified the `employee` and `salary` Service DNS names.

Evidence: [Employee and Salary connectivity](screenshots/04-employee-salary-connectivity.jpg).

### Frontend and Webserver Setup

The Frontend pod serves the React application on port `3000`. The Nginx Webserver pod forwards frontend traffic and routes API paths to their Kubernetes Services.

The Webserver Service uses NodePort `30300`. The verified URL on this system was:

```text
http://192.168.49.2:30300
```

The Minikube IP may differ on another system. The browser Salary page displayed the record obtained through the Salary API and Elasticsearch.

Evidence: [Frontend through Webserver](screenshots/05-frontend-through-webserver.jpg).

### System Settings and Validation

- All seven main pods were Ready with zero restarts at evidence capture.
- The shared Attendance/MySQL pod was `2/2` Ready.
- MySQL and Elasticsearch use persistent volumes.
- Readiness probes and container memory limits are defined.
- Local lab credentials are included for reproducibility; the database Services are internal ClusterIP Services.
- These are standalone Pods as requested, not Deployments. Deleted pods are not automatically recreated by a Deployment controller.

The existing Minikube container's memory limit was increased from 2 GiB to 3 GiB for the combined demonstrations. During setup, Elasticsearch initially refused shard allocation because the host disk exceeded its high watermark. With approval, unused Docker build cache was cleared; allocation was retried and cluster health became green. Images, containers, database volumes and the transfer archive were preserved.

Evidence: [All pods, Services and full validation](screenshots/06-all-pods-full-validation.jpg).

### How to Run

Ensure:
- Docker and Minikube are installed and running.
- The five `happy/ot-*:assignment4` images, MySQL and Elasticsearch images from Assignment 4 are present in Docker. Build them using Assignment 4 or import its separately transferred image archive.
- The cluster has sufficient free memory and disk space. This run used a 3 GiB Minikube container limit.
- NodePort `30300` is available.

For a new Minikube cluster:

```bash
minikube start --driver=docker --cpus=2 --memory=3072
```

Deploy the main application:

```bash
cd assignment5
./scripts/deploy.sh
minikube kubectl -- get pods,svc -n ot-assignment5
```

The script loads the images into Minikube, applies the manifests and waits for all main pods to be Ready.

Validate the full application:

```bash
python3 scripts/validate.py "http://$(minikube ip):30300"
```

Deploy and validate the shared-pod option:

```bash
minikube kubectl -- apply -f option2/attendance-mysql.yaml
minikube kubectl -- wait -n ot-assignment5-option2 --for=condition=Ready pod/attendance-mysql --timeout=300s
./scripts/validate-option2.sh
```

If direct NodePort access is unavailable on the host, use port forwarding in a separate terminal:

```bash
minikube kubectl -- port-forward -n ot-assignment5 svc/webserver 8500:80
```

Then open `http://127.0.0.1:8500`. The NodePort route was used for the submitted evidence; port forwarding is an alternative access method.

## Screenshot Evidence

Six screenshots were captured and visually inspected. Command evidence screenshots contain captured output rendered in a browser report. The Frontend screenshot shows the actual application UI. Raw verification output is retained under `logs/`.

| Screenshot | Requirement demonstrated |
| --- | --- |
| [01 - Separate pods](screenshots/01-separate-attendance-mysql.jpg) | Attendance and MySQL pods, connection health and saved database row |
| [02 - Shared pod](screenshots/02-same-pod-attendance-mysql.jpg) | Two Ready containers, localhost configuration and successful writes/reads |
| [03 - Elasticsearch](screenshots/03-elasticsearch-green.jpg) | Ready Elasticsearch pod, green health and stored employee data |
| [04 - Employee and Salary](screenshots/04-employee-salary-connectivity.jpg) | Ready API pods and matching data through Service DNS |
| [05 - Frontend and Webserver](screenshots/05-frontend-through-webserver.jpg) | Browser displays Salary data through the Webserver NodePort |
| [06 - Full validation](screenshots/06-all-pods-full-validation.jpg) | All main pods Ready, Services and end-to-end API/frontend checks |
