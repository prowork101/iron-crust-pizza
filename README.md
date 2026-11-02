# Iron Crust Pizza

Spring Boot pizza ordering application with Helm, Argo CD and AWS Terraform HCL in a single repository.

## Intended architecture

- AWS VPC spanning two AZs; EKS managed node group desired size 3.
- Three Spring Boot replicas on EKS. Argo CD is a separate Kubernetes application comprising multiple pods.
- Amazon RDS PostgreSQL, Amazon ECR and security/IAM modules.
- Helm chart: `kubernetes/charts/iron-crust-pizza/`.
- Argo CD Application: `kubernetes/argocd/applications/iron-crust-pizza.yaml`.
- GitHub Actions Terraform workflow is **intentionally a blank placeholder**, per request.
- GitLab CI file is a demo placeholder, not a deployment pipeline.

## Helm / Argo CD setup

1. Build and push the Spring Boot image to the ECR repository, then set `image.repository` and `image.tag` in `values.yaml`.
2. Provision an `iron-crust-db` Kubernetes Secret with `url`, `username` and `password` keys, using an approved secrets-management workflow. Do not commit credentials.
3. Install Argo CD in the cluster (Terraform module exists, but `enable_argocd` is false by default). Argo CD Helm install may require a separate apply after EKS is available.
4. Replace `REPLACE_ORG` in the Argo CD Application manifest with the actual Git repository owner. Argo CD must have Git access.
5. `kubectl apply -f kubernetes/argocd/applications/iron-crust-pizza.yaml` after Argo CD and prerequisites are ready.
6. The chart defaults to `ingress.enabled=false`. To expose via public ALB, install and configure AWS Load Balancer Controller with its IAM permissions, configure TLS certificate and DNS, and enable ingress.

## Terraform

Terraform source: `terraform/environments/dev/`. Configure `terraform.tfvars` and the S3 backend from examples, then run `terraform init -backend-config=backend.hcl`, `terraform fmt -check -recursive`, `terraform validate`, and `terraform plan` with approved AWS credentials.

## Known implementation gaps

This is **not yet a deployable end-to-end AWS stack**. The ALB controller and IAM permissions, CloudFront, Route 53, S3 asset buckets, application secrets delivery and AWS-specific provisioning prerequisites remain unimplemented. Some Terraform settings and version compatibility require verification. Terraform and Helm binaries are not installed in the build environment, so full CLI validation was not possible. No AWS deployment was executed.
