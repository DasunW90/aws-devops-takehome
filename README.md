# AWS DevOps Take-Home Assignment

This repository contains the hands-on demo of **Terraform-provisioned ECS Fargate with Application Load Balancer and CPU target-tracking autoscaling**.

## Repository structure

```text
.
├── README.md
├── .github/
│   └── workflows/
│       └── terraform.yml
└── terraform/
    ├── versions.tf
    ├── variables.tf
    ├── main.tf
    ├── outputs.tf
    └── modules/
        ├── network/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        ├── load_balancer/
        │   ├── main.tf
        │   ├── variables.tf
        │   └── outputs.tf
        └── ecs_service/
            ├── main.tf
            ├── variables.tf
            └── outputs.tf
```

## Demo scope

The Terraform demo provisions:
- A VPC, two public subnets with internet gateway, two private subnets with EIP attached NAT gateway
- An internet-facing ALB and target group.
- An ECS Fargate cluster and service with two initial tasks.
- CloudWatch log group and ECS task execution role.
- ECS service CPU target-tracking autoscaling (minimum 2, maximum 6 tasks).
- ECS deployment circuit breaker with rollback.

**Important:** This is a deliberately small demonstration, not the complete production architecture. It uses a public NGINX image and private subnets with private task IPs to keep the demo compact. The architecture proposal describes the production private-subnet/NAT design. The demo does not create RDS, SQS, worker services, fixed egress IPs, HTTPS certificates or a production CI/CD workflow.

## Prerequisites

- Terraform >= 1.6
- AWS CLI v2
- An AWS account with permissions to create VPC, EC2 networking, ELB, ECS, IAM, CloudWatch Logs and Application Auto Scaling resources.
- AWS credentials configured locally (for example `aws configure` or an AWS SSO profile).
- A region with at least two available Availability Zones.

Do not commit AWS credentials or state files. Use a dedicated sandbox account and set a budget alert before applying.

## Run / inspect

## GitHub Actions deployment

The repository includes one combined Terraform workflow:

- Pull requests that change `terraform/**` or the workflow run formatting, validation and a state-backed plan.
- Pushes to `main` run formatting, validation, planning and apply.
- Manual runs accept a `branch` or tag and a `terraform_action` of `plan`, `apply`, or `destroy`. Apply and destroy use the GitHub `develop` environment.

### AWS setup

Configure GitHub Actions to assume an AWS role using OIDC instead of storing access keys:

1. Create an IAM OIDC identity provider for `https://token.actions.githubusercontent.com`.
2. Create an IAM role with a trust policy limited to this repository and the `develop` environment.
3. Grant the role permission for the Terraform resources, the S3 state bucket and DynamoDB lock table.
4. In GitHub, add the role ARN as the repository secret `AWS_ROLE_ARN`.
5. Optionally add repository variables `AWS_REGION`, `PROJECT_NAME` and `CONTAINER_IMAGE`. Their defaults match this demo.
6. Create a GitHub environment named `develop` and add required reviewers if apply approval is needed.

The IAM trust policy should use the subject `repo:<owner>/<repository>:environment:develop` for environment-protected deployment jobs. Pull-request plans use a separate workflow and need a trust subject such as `repo:<owner>/<repository>:pull_request` if repository policy validation is intended.

The backend currently uses `remarcable-tf-state-bucket`, `env/terraform.tfstate`, `remarcable-tf-locks` and `ca-central-1`. Those resources must exist and be owned by the deployment role before running the workflows.

Manual runs are available from **Actions -> Terraform -> Run workflow**. Enter the branch or tag and choose `plan`, `apply`, or `destroy`.

From the repository root:

```bash
cd terraform
terraform init
terraform fmt -check
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output application_url
```

Open the printed URL. The default NGINX landing page should be returned. Allow a minute or two for target registration and health checks.

Inspect resources:
- ECS: AWS Console → ECS → Clusters → `remarcable-cluster` → Services.
- Scaling: ECS service → Service auto scaling / Application Auto Scaling.
- Logs: CloudWatch → Log groups → `/ecs/remarcable`.
- Load balancer: EC2 → Load Balancers.

To observe scaling, generate sustained traffic against the output URL from a load-test client you control. The small NGINX task may not produce enough CPU load with light traffic; autoscaling is driven by ECS service average CPU and can take several minutes. Do not run high-volume tests against shared or production systems.

## Destroy

From `terraform/`:

```bash
terraform destroy
```

Review the plan and confirm. Also verify in the AWS console that the ALB, ECS service/cluster, log group, VPC and related resources have been removed. If a destroy fails, inspect dependencies and retry after resolving the reported issue.

## Assumptions and shortcuts

- The demo is deployed in a personal/sandbox AWS account.
- The sample NGINX container stands in for the real Python API.
- Two private and public subnets in two availability zones are used in this demo.
- HTTP is used only for the demo. Production should use HTTPS with ACM, redirect HTTP to HTTPS, and consider AWS WAF.
- The demo shows CPU target tracking only. Production API scaling should consider CPU, memory, request count/latency and minimum warm capacity. Worker scaling should be driven by SQS backlog and oldest-message age.
- The image is tag-based for convenience. Production should use immutable image digests from ECR and scan images before promotion.
- Terraform state is remote for this demo. It uses encrypted remote state in S3 with locking, versioning, access controls and a documented recovery process.
- The architecture assumes the application can be made stateless and its expensive tasks can be moved behind an asynchronous job boundary.

## What I would do next

1. Verify partner allowlist requirements.
2. Add separate API and worker task definitions, SQS queue/DLQ and queue-depth-based worker autoscaling.
3. Replace the sample image with a Python application image in ECR; add health/readiness endpoints and immutable digest deployment.
4. Extend CI/CD with unit/integration tests, image build and scan, and promotion of immutable ECR image digests.
5. Add OTel instrumentation and dashboards/alerts for API latency, errors, task health, queue age and database pressure.
6. Add RDS Multi-AZ, RDS Proxy, backup/restore validation and a tested bulk-ingestion strategy.
7. Add HTTPS, WAF, Secrets Manager, KMS, least-privilege task roles, private networking and security scanning.
8. Add load tests and failure-injection exercises to tune scaling thresholds and establish evidence against agreed SLOs.

## AI tooling disclosure

- **Tools used:** ChatGPT (GPT-6) assisted with initial document structure, architecture drafting and Terraform boilerplate.
- **Prompts & modifications:** The generated material was organized into a phased ECS/Fargate design and a Terraform autoscaling demo. The submitter must review and modify the design, resource sizing, security posture, costs and code to match their own reasoning and environment.
- **Verification:** Before submission, run `terraform fmt`, `terraform validate` and `terraform plan` in a sandbox AWS account; inspect the resulting resources, test the endpoint and autoscaling, and verify `terraform destroy`. Consult current AWS and Terraform provider documentation for any provider-version changes.
- **Exclusions / responsibility:** AI-generated content is a starting draft, not proof of a working deployment. Do not submit code or rationale you have not personally reviewed, tested and can explain. Replace this disclosure with an accurate account of the tools and modifications actually used.


## Terraform module layout

The Terraform demo is split into three reusable child modules:

- `terraform/modules/network`: VPC, public subnets, internet gateway, and public routing.
- `terraform/modules/load_balancer`: ALB, ALB security group, ECS task security group, target group, listener, and health check.
- `terraform/modules/ecs_service`: ECS cluster, Fargate task definition/service, execution role, CloudWatch log group, and CPU/memory target-tracking autoscaling.

The root `terraform/main.tf` composes the modules. Configure inputs in a `terraform.tfvars` file or with `-var` arguments.

### Validate the modular configuration

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

### Demo scope / production follow-up

This is a deliberately small demo: For production, use HTTPS with ACM, restrict ingress, and consider separate task roles and secrets. The ALB security group is the only permitted ingress source to the task security group.
