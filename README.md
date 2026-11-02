
# Iron Crust Pizza

## 1. Overview

Iron Crust Pizza is a Chicago style deep dish pizza ordering platform developed using Java Spring Boot and PostgreSQL. The project demonstrates cloud-native application architecture, Infrastructure as Code (IaC), Kubernetes orchestration, GitOps, and DevSecOps automation on Amazon Web Services (AWS).

The platform supports digital pizza ordering, menu management, customer information, order processing, and persistent data storage. Its architecture is designed for scalability, security, automated delivery, and operational observability.

---

## 2. Technologies

- **Application:** Java 21, Spring Boot 3, Maven, Spring Data JPA, HTML, CSS, JavaScript
- **Cloud:** AWS, Route 53, CloudFront, S3, VPC, ALB, EKS, ECR, RDS
- **Infrastructure as Code:** Terraform HCL
- **Containers and Orchestration:** Docker, Kubernetes, Helm
- **GitOps:** Argo CD
- **CI/CD:** GitLab CI/CD, GitHub Actions
- **Security:** IAM, security groups, private networking, encryption, least privilege
- **Observability:** CloudWatch, Prometheus, Grafana
- **Database:** PostgreSQL
- **Version Control:** Git, GitHub

---

## 3. Architecture

- **DNS:** Amazon Route 53
- **Content Delivery:** Amazon CloudFront
- **Static Storage:** Amazon S3
- **Networking:** AWS VPC, public and private subnets, route tables, Internet Gateway, NAT Gateway
- **Load Balancing:** Application Load Balancer (ALB)
- **Compute:** Amazon EKS with three worker nodes
- **Application:** Java Spring Boot with three Kubernetes replicas
- **Database:** Amazon RDS PostgreSQL
- **Container Registry:** Amazon ECR
- **Security:** AWS IAM, security groups, encryption, private networking
- **Monitoring:** Amazon CloudWatch, Prometheus, Grafana
- **GitOps:** Argo CD and Helm

### Application Delivery

GitHub → GitLab CI/CD → Docker → Amazon ECR → Helm → Argo CD → Amazon EKS

### Infrastructure Automation

GitHub Actions → Terraform → AWS

### Observability

CloudWatch, Prometheus, Grafana

---

## 4. Implementation

- **Infrastructure:** Designed modular AWS infrastructure using Terraform HCL, integrating VPC networking, Amazon EKS, RDS PostgreSQL, IAM, and load balancing.
- **Deployment Automation:** Integrated Docker, Kubernetes, Helm, and Argo CD with GitLab CI/CD and GitHub Actions for container orchestration, GitOps, and DevSecOps automation.
- **Workflow Automation:** Developed GitHub Actions workflows for infrastructure management, security validation, repository synchronization, and monitoring.
- **Security & Observability:** Incorporated private networking, least privilege access, CloudWatch, Prometheus, and Grafana to support secure operations, monitoring, and troubleshooting.

---

## 5. Business Case

- **Digital Ordering:** Streamlines customer orders, menu management, and transaction processing.
- **Scalability & Reliability:** Supports application availability, automated deployments, and infrastructure consistency.
- **Operational Efficiency:** Reduces manual processes through DevSecOps automation, monitoring, and cloud resource optimization.

