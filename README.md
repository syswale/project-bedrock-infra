# Project Bedrock: InnovateMart on Amazon EKS

Terraform and Kubernetes code that runs **InnovateMart**, a microservices retail app, on Amazon EKS. AWS managed databases replace the in-cluster ones, an S3 bucket triggers a Lambda function, and GitHub Actions runs Terraform. This was my AltSchool Africa Cloud Engineering capstone.

## Architecture

```mermaid
flowchart LR
    user([Customer]) -->|HTTP| alb[Application Load Balancer<br/>created by AWS LB Controller]

    subgraph vpc["VPC 10.0.0.0/16 (us-east-1)"]
        subgraph pub["Public subnets 1a / 1b"]
            alb
            nat[NAT Gateway]
        end
        subgraph priv["Private subnets 1a / 1b"]
            subgraph eks["EKS cluster: project-bedrock-cluster"]
                ui[ui] --> catalog[catalog]
                ui --> carts[carts]
                ui --> orders[orders]
                ui --> checkout[checkout]
            end
            mysql[(RDS MySQL<br/>catalog)]
            pg[(RDS PostgreSQL<br/>orders)]
        end
    end

    alb --> ui
    catalog --> mysql
    orders --> pg
    carts --> ddb[(DynamoDB<br/>bedrock-carts)]
    eks -.->|outbound via| nat
    sm[Secrets Manager<br/>DB credentials] -.-> eks

    dev([Uploader]) -->|PutObject| s3[(S3 assets bucket)]
    s3 -->|ObjectCreated| lambda[Lambda<br/>bedrock-asset-processor]
    lambda --> cw[CloudWatch Logs]

    gha[GitHub Actions] -->|terraform plan / apply| vpc
```

The original hand-drawn diagram is in [`docs/architecture.png`](docs/architecture.png).

## What gets built

| Area | Resources | File |
|---|---|---|
| Network | VPC, 2 public and 2 private subnets across two AZs, Internet Gateway, one NAT Gateway, route tables | `terraform/vpc.tf` |
| Kubernetes | EKS 1.34 with all control-plane log types on, and a managed node group (2 to 3 `t3.small`) in the private subnets | `terraform/eks.tf` |
| Ingress | OIDC provider plus an IRSA role for the AWS Load Balancer Controller | `terraform/addons.tf` |
| Data | RDS MySQL 8.0 (catalog), RDS PostgreSQL 15 (orders), DynamoDB (carts). The RDS instances are private and only reachable from the cluster security group | `terraform/data.tf`, `terraform/security.tf` |
| Secrets | Random DB passwords stored in Secrets Manager and SSM SecureString. Nodes can read only those two secrets | `terraform/data.tf`, `terraform/eks.tf` |
| Serverless | S3 bucket, then an `ObjectCreated` event, then a Python 3.11 Lambda that logs each upload | `terraform/serverless.tf`, `terraform/src/` |
| Access | Read-only IAM user `bedrock-dev-view` for the reviewers, with `s3:PutObject` on the assets bucket only | `terraform/iam.tf` |
| State | Remote state in S3 | `terraform/providers.tf` |
| App | Kustomize overlay that deletes the in-cluster databases, points the services at RDS and DynamoDB through Secrets, and exposes `ui` through an ALB Ingress | `k8s/overlays/` |

## Deploy

**Prerequisites:** Terraform 1.5 or later, AWS CLI v2, `kubectl`, `helm`, and an S3 bucket for remote state (set it in `terraform/providers.tf`).

```bash
cd terraform
terraform init
terraform plan
terraform apply

aws eks update-kubeconfig --name project-bedrock-cluster --region us-east-1

# AWS Load Balancer Controller (uses the IRSA role from addons.tf)
helm repo add eks https://aws.github.io/eks-charts
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system --set clusterName=project-bedrock-cluster \
  --set serviceAccount.create=true \
  --set serviceAccount.annotations."eks\.amazonaws\.com/role-arn"=$(terraform output -raw aws_lbc_role_arn)

# Application
kubectl create namespace retail-app
kubectl apply -k ../k8s/overlays
kubectl get ingress -n retail-app   # ALB address
```

Before the app can reach RDS, put the real endpoint and password from Secrets Manager into the Kubernetes Secrets in `k8s/overlays/secrets.yaml`. The file in the repo only has placeholders.

## CI/CD

`.github/workflows/terraform.yml` runs `terraform init`, `plan` and `apply` from `terraform/`, using repository secrets for AWS credentials.

## Lesson: the pod limit on small nodes

The first node group used `t3.micro` because of free-tier limits. The app pods stayed **Pending** even though the nodes were up. The cause was the VPC CNI: every pod gets an IP from the node's network interfaces (ENIs), and a `t3.micro` can only hold **4 pods**. The system pods (CoreDNS, kube-proxy, aws-node, the LB controller) used all of them.

The node group now uses `t3.small`, which allows 11 pods per node and has twice the memory. Prefix delegation on the VPC CNI is the other way out. The takeaway: on EKS, instance size limits **pod count**, not just CPU and memory.

## Known limitations and next steps

- **The pipeline applies on pull requests too.** The workflow has no `if:` on the apply step, so a PR runs `apply` as well as `plan`. Next fix: limit apply to `push` on `main`, and post the plan as a PR comment.
- **Long-lived AWS keys in CI.** Next step: GitHub OIDC with a deploy role, so there are no static keys at all.
- **One NAT Gateway.** It saves money, but it makes AZ `a` a single point of failure for outbound traffic.
- **Secrets are synced by hand.** The External Secrets Operator would sync Secrets Manager into Kubernetes on its own.

## Tear down

```bash
kubectl delete -k k8s/overlays        # removes the ALB before Terraform deletes the VPC
cd terraform && terraform destroy
```

Delete the Ingress first. If you don't, the ALB created by the controller keeps the VPC from being deleted.

## Repository layout

```text
.github/workflows/terraform.yml   CI pipeline
terraform/                        all AWS infrastructure
terraform/src/lambda_function.py  S3-triggered Lambda
k8s/overlays/                     Kustomize overlay for the retail app
aws-auth.yaml, rbac-view.yaml     cluster access for the read-only user
docs/architecture.png             architecture diagram
```
