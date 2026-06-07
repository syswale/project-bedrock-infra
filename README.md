# Project Bedrock: InnovateMart Infrastructure

This repository contains the Infrastructure as Code (IaC) and Kubernetes deployment manifests for InnovateMart, a modern microservices-based retail application. 

## Tech Stack
* **Cloud Provider:** Amazon Web Services (AWS)
* **Infrastructure as Code:** Terraform
* **Container Orchestration:** Amazon EKS (Kubernetes)
* **Managed Data Layer:** Amazon RDS (MySQL, PostgreSQL), Amazon DynamoDB
* **Event-Driven Serverless:** AWS S3 & Lambda 
* **CI/CD:** GitHub Actions

## Repository Structure
* `.github/workflows/` - CI/CD pipeline definitions
* `terraform/` - Terraform code for VPC, EKS, RDS, and IAM infrastructure
* `terraform/src/` - Python source code for the S3-triggered Lambda function
* `k8s/` - Kubernetes manifests and environment configurations
* `docs/` - Architecture diagram

## Deployment
Infrastructure provisioning and application deployment are fully automated via GitHub Actions.
1. Opening a Pull Request triggers a `terraform plan` for infrastructure review.
2. Merging to the `main` branch triggers `terraform apply`, provisioning the AWS resources and applying the Kubernetes manifests.

## Important Note: Compute Limitations
Due to strict `free-tier-eligible` account constraints on the provided AWS environment, this cluster is provisioned using `t3.micro` instances rather than the recommended `t3.medium`. Because of the Elastic Network Interface (ENI) limits on `t3.micro` nodes (maximum 4 pods per node, which are consumed by system pods), application pods will remain in a `Pending` state due to insufficient compute capacity. 

The underlying networking, IAM security, database firewalls, and CI/CD pipelines are fully verified and operational.
