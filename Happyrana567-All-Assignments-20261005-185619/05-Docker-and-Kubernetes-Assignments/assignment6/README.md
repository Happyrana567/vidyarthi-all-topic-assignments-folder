# Kubernetes Assignment 6 - OT-Microservice Deployment using Deployments and ReplicaSets

This assignment demonstrates how to deploy the OT-Microservice application on Kubernetes using Deployments and ReplicaSets. It uses Kubernetes resources to manage application replicas, maintain the desired state, and expose the application through Services.

## Assignment Overview

The OT-Microservice application is deployed in a dedicated Kubernetes namespace, `ot-assignment6`, to demonstrate how multiple application components run together in a Kubernetes environment.

The assignment focuses on:
- Deploying application components using Kubernetes Deployments
- Understanding how Deployments manage ReplicaSets
- Maintaining the desired number of application replicas
- Configuring communication between microservices using Kubernetes Services
- Managing application configuration using ConfigMaps
- Using PersistentVolumeClaims for persistent storage
- Exposing the webserver using a NodePort Service
- Verifying application resources and HTTP routing

## Technologies Used

- Kubernetes
- Minikube
- Docker
- kubectl
- YAML Manifests
- MySQL
- Elasticsearch
- Nginx

## Assignment Structure

```text
assignment6/
├── manifests/
│   ├── 00-namespace-config.yaml
│   ├── 01-mysql.yaml
│   ├── 02-elasticsearch.yaml
│   ├── 03-attendance.yaml
│   ├── 04-employee.yaml
│   ├── 05-salary.yaml
│   ├── 06-frontend.yaml
│   └── 07-webserver.yaml
├── logs/
├── screenshots/
└── README.md
```


## Features Managed by the Deployment

### Kubernetes Deployment and ReplicaSet Management

Deployments manage the desired state of application components and create ReplicaSets to maintain the required number of Pods.

The application includes:
- Attendance
- Elasticsearch
- Employee
- MySQL
- Salary
- Frontend
- Webserver

Multiple replicas are configured for the application components where required. MySQL and Elasticsearch use one replica each.

### Database Management

MySQL provides database services for the application.

- Database: `attendance_db`
- Application user: `attendance`
- Service port: `3306`
- Persistent storage through a PersistentVolumeClaim

### Elasticsearch Management

Elasticsearch provides search and indexing functionality for the application.

- Service port: `9200`
- Single-node configuration
- Security disabled for the lab environment
- Persistent storage through a PersistentVolumeClaim
- Readiness probe for checking service health

### Microservice Communication

Kubernetes ClusterIP Services allow the application components to communicate with one another using service names.

Configured service endpoints include:
- Attendance: `8081`
- Employee: `8083`
- Salary: `8080`
- Frontend: `3000`
- MySQL: `3306`
- Elasticsearch: `9200`

### Configuration Management

Kubernetes ConfigMaps store application configuration separately from container images.

The assignment uses configuration for:
- Attendance service and MySQL connection
- Employee service and Elasticsearch connection
- Nginx webserver routing

### Webserver and Application Routing

The Nginx webserver routes incoming requests to the appropriate application component.

- `/attendance/` routes to Attendance
- `/employee/` routes to Employee
- `/salary/` routes to Salary
- `/` routes to Frontend

The webserver is exposed through a Kubernetes NodePort Service on port `30306`.

### Persistent Storage

PersistentVolumeClaims are used to request persistent storage for MySQL and Elasticsearch data, helping retain data independently of individual Pod lifecycles.

## How to Run

### Prerequisites

Ensure the following are installed and configured:

- Docker
- Minikube
- `kubectl`, or access through `minikube kubectl`
- The required container images are available locally or can be pulled

### Start Minikube

```bash
minikube start --driver=docker
minikube status
minikube kubectl -- get nodes
```

### Deploy the Application

Apply all manifests in dependency order:

```bash
minikube kubectl -- apply -f manifests/00-namespace-config.yaml
minikube kubectl -- apply -f manifests/01-mysql.yaml
minikube kubectl -- apply -f manifests/02-elasticsearch.yaml
minikube kubectl -- apply -f manifests/03-attendance.yaml
minikube kubectl -- apply -f manifests/04-employee.yaml
minikube kubectl -- apply -f manifests/05-salary.yaml
minikube kubectl -- apply -f manifests/06-frontend.yaml
minikube kubectl -- apply -f manifests/07-webserver.yaml
```

Verify the Deployment rollouts:

```bash
minikube kubectl -- rollout status deployment/mysql -n ot-assignment6
minikube kubectl -- rollout status deployment/elasticsearch -n ot-assignment6
minikube kubectl -- rollout status deployment/attendance -n ot-assignment6
minikube kubectl -- rollout status deployment/employee -n ot-assignment6
minikube kubectl -- rollout status deployment/salary -n ot-assignment6
minikube kubectl -- rollout status deployment/frontend -n ot-assignment6
minikube kubectl -- rollout status deployment/webserver -n ot-assignment6
```

### Verify Deployments, ReplicaSets, Pods, and Services

```bash
minikube kubectl -- get deployments,replicasets,pods,services -n ot-assignment6
```

Check the status of an individual Deployment:

```bash
minikube kubectl -- rollout status deployment/attendance -n ot-assignment6
```

Replace `attendance` with the name of the Deployment you want to verify.

### Test Application Routing

Forward a local port to the webserver Service:

```bash
minikube kubectl -- port-forward -n ot-assignment6 service/webserver 18080:80
```

In a separate terminal, test the webserver response:

```bash
curl -i --max-time 10 http://127.0.0.1:18080/
```

A successful HTTP response confirms that the webserver is responding. Verify individual application routes separately to confirm their respective backends are accessible.

## Screenshots

The `screenshots/` directory contains evidence of:
1. Minikube status and node readiness
2. Namespace and ConfigMaps
3. MySQL Deployment and ReplicaSet
4. Elasticsearch Deployment and ReplicaSet
5. Attendance, Employee, and Salary resources
6. Application routing test
7. Final verification of Deployments, ReplicaSets, Pods, and Services

## Learning Outcomes

- Understand the relationship between Kubernetes Deployments, ReplicaSets, and Pods.
- Deploy a multi-component application using YAML manifests.
- Configure service discovery and communication between microservices.
- Use ConfigMaps and PersistentVolumeClaims.
- Verify application health and test HTTP routing through a Kubernetes Service.
