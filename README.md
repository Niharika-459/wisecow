# Wisecow – DevOps Assessment

A hands-on DevOps implementation demonstrating containerization, Kubernetes orchestration, CI/CD automation, TLS configuration, and Linux/Python monitoring automation.

## Project Overview

This repository contains two implementations for the DevOps assessment.

### Problem Statement 1 – Wisecow Containerization and Deployment

The Wisecow application is containerized using Docker and deployed on Kubernetes using Minikube.

**Implemented features:**
- Docker image creation and containerization.
- Kubernetes Deployment with two replicas.
- Kubernetes Service for application access.
- GitHub Actions CI pipeline.
- Automated Docker image build and push to GitHub Container Registry (GHCR).
- Continuous Deployment to Minikube using a self-hosted GitHub Actions runner.
- NGINX Ingress Controller.
- HTTPS configuration using a self-signed TLS certificate and Kubernetes Secret.

### Architecture

```text
             Developer Push
                   |
                   v
              GitHub Repo
                   |
                   v
          GitHub Actions CI
                   |
                   v
           Docker Image Build
                   |
                   v
          GitHub Container Registry
                   |
                   v
          Self-hosted Runner
                   |
                   v
               Minikube
                   |
             Kubernetes
                   |
             NGINX Ingress
                   |
              HTTPS / TLS
                   |
             Wisecow Service
                   |
              Wisecow Pods
                (2 replicas)
```

## Technologies Used

- Docker
- Kubernetes
- Minikube
- GitHub Actions
- GitHub Container Registry
- NGINX Ingress Controller
- TLS / OpenSSL
- Bash
- Python
- Linux

## Repository Structure

```text
wisecow/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
│
├── scripts/
│   ├── system_health.sh
│   └── app_health_check.py
│
├── tls/                  # Local TLS files; not committed
│
├── Dockerfile
├── .gitignore
└── README.md
```

## Docker Containerization

The application is packaged into a Docker image using a custom Dockerfile.

The container includes:
- Ubuntu base image.
- Fortune-mod.
- Cowsay.
- Netcat.
- Bash.

Build the Docker image:

```bash
docker build -t wisecow:v1 .
```

Run the container:

```bash
docker run -d \
  --name wisecow-container \
  -p 4499:4499 \
  wisecow:v1
```

Access the application:

```text
http://localhost:4499
```

## Kubernetes Deployment

The application is deployed to a local Minikube cluster.

Start Minikube:

```bash
minikube start
```

Create the namespace:

```bash
kubectl create namespace wisecow
```

Deploy the application:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

Verify the deployment:

```bash
kubectl get deployments -n wisecow
kubectl get pods -n wisecow
kubectl get services -n wisecow
```

The Deployment maintains two application replicas.

## CI/CD Automation

GitHub Actions automates the build, image publishing, and deployment process.

Workflow file:

```text
.github/workflows/ci.yml
```

## Continuous Integration (CI)

On pushes to the main branch:

GitHub Actions checks out the repository.

Docker Buildx is configured.

The workflow authenticates with GHCR.

The Docker image is built.

The image is pushed to GHCR with latest and commit SHA tags.

Pull requests trigger the build job without publishing an image.

## Continuous Deployment (CD)

After a successful image build and push:

The deployment job runs on a self-hosted GitHub Actions runner.

The runner accesses the local Minikube cluster.

Kubernetes Deployment is updated with the newly published image.

Rollout status is checked to confirm deployment completion.

The deployment job runs only for pushes to the main branch.

# Container image:

ghcr.io/niharika-459/wisecow:latest

The self-hosted runner is used because the local Minikube cluster is not directly accessible from GitHub-hosted runners.

## HTTPS and TLS Configuration

HTTPS is implemented using the NGINX Ingress Controller and a self-signed TLS certificate.

## TLS workflow

1.Enable the Minikube Ingress addon.

2.Generate a self-signed certificate using OpenSSL.

3.Create a Kubernetes TLS Secret.

4.Configure the Ingress resource to use the TLS Secret.

5.Route HTTPS requests to the Wisecow Service.

--Enable Ingress:--

minikube addons enable ingress

Generate a certificate:

mkdir -p tls

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls/tls.key \
  -out tls/tls.crt \
  -subj "/CN=wisecow.local/O=Wisecow" \
  -addext "subjectAltName=DNS:wisecow.local"

Create the TLS Secret:

kubectl create secret tls wisecow-tls \
  --cert=tls/tls.crt \
  --key=tls/tls.key \
  -n wisecow

Apply the Ingress configuration:

kubectl apply -f k8s/ingress.yaml

## Access the application over HTTPS

Start port forwarding:

kubectl port-forward \
  -n ingress-nginx \
  svc/ingress-nginx-controller 8443:443

Add the following entry to the Windows hosts file:

127.0.0.1 wisecow.local

Open:

https://wisecow.local:8443

Because the certificate is self-signed, the browser may display a certificate warning.

For command-line verification:

curl -k --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443

Security note: The self-signed certificate is intended for local demonstration. Production environments should use certificates issued by a trusted Certificate Authority.

The TLS private key and certificate are excluded from Git using .gitignore. The Kubernetes TLS Secret is created locally and is not stored in the repository.
----------------------------------------------------------
##  Problem Statement 2 – Automation Scripts ###

Two scripts are implemented to demonstrate system monitoring and application availability monitoring.

## 1. System Health Monitoring – Bash

File:

scripts/system_health.sh

Features

->CPU utilization monitoring.

->Memory utilization monitoring.

->Disk utilization monitoring.

->Running process count.

->Configurable resource thresholds.

->Warning alerts when utilization reaches or exceeds configured thresholds.

# Default thresholds

Resource             Threshold

CPU                      80%

Memory                   80%

Disk                     80%

-----Execution------

cd scripts
chmod +x system_health.sh
./system_health.sh

Sample output

==================================
       SYSTEM HEALTH REPORT
==================================
CPU Usage: 18%
CPU Status: HEALTHY
Memory Usage: 28%
Memory Status: HEALTHY
Disk Usage: 1%
Disk Status: HEALTHY
Running Processes: 64
==================================
       HEALTH CHECK COMPLETE
==================================

## 2. Application Health Checker – Python  ##

File:

scripts/app_health_check.py

# Features

->Checks application availability using HTTP/HTTPS.

->Reports HTTP response status codes.

->Measures application response time.

->Identifies connection failures and unavailable services.

->Uses certificate validation for the local self-signed HTTPS endpoint.

->Returns a non-zero exit status when the application is unavailable.

------Execution------

For the local Wisecow HTTPS endpoint:

python3 scripts/app_health_check.py \
  https://wisecow.local:8443

The local tls/tls.crt certificate must be present for certificate verification.

# Successful health check

=============================================
       APPLICATION HEALTH CHECK
=============================================
URL: https://wisecow.local:8443
HTTP Status: 200
Response Time: 96.21 ms
Application Status: UP
=============================================

# Failure detection example

python3 scripts/app_health_check.py \
  https://wisecow.local:9999

Expected result:

Application Status: DOWN

## Testing Summary ##

Component    Test performed                                      Result

Docker       Container build and execution                       Successful

Kubernetes   Application deployment with two replicas             Successful

CI           Image build and push to GHCR                          Successful

CD           Automated deployment to Minikube                      Successful

TLS          HTTPS access through NGINX Ingress                    Successful

System monitoring CPU, memory, disk and process checks             Successful

Threshold alerts   CPU warning threshold test                      Successful

Application checker HTTPS endpoint returning HTTP 200               Successful

Failure detection   Connection refused scenario                      Successful

##  Important Security Considerations

->TLS private keys must never be committed to Git.

->The repository uses a self-signed certificate for local testing.

->Production deployments should use trusted certificates.

->The self-hosted GitHub Actions runner should execute only trusted workflows and trusted code. Self-hosted runners on public repositories carry security risks from untrusted contributions.

->Resource requests and limits are configured for the Kubernetes application containers.
