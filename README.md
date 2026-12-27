# Golden Owl DevOps Internship - Solution

| | |
|---|---|
| Deployment | http://goldenowl-alb-495750576.ap-southeast-1.elb.amazonaws.com |
| Docker image size | 63.1 MB (compressed, as stored in Amazon ECR) |

## How it works
- **Docker** (`src/Dockerfile`): multi-stage build. The final image is bare `alpine:3.25` with only the `node` binary and production dependencies, running as `nobody`.
- **CI** (`.github/workflows/ci.yml`): on push to `feature/**` and on pull requests to `master`, runs lint, unit tests, a Docker build and a Trivy scan. The scan does not fail the build; its summary is posted as a PR comment.
- **CD** (`.github/workflows/cd.yml`): on push to `master`, reruns CI, pushes the image to Amazon ECR and deploys it to ECS Fargate. GitHub logs in to AWS through OIDC, so no AWS keys are stored. A failed deployment is rolled back by the ECS circuit breaker and the workflow fails.
- **Infrastructure** (`infra/`, Terraform): VPC with public subnets in 2 availability zones, an Application Load Balancer, and an ECS Fargate service scaled from 2 to 4 tasks on average CPU (target 50%).

## CI/CD flow
![CI/CD flow](docs/ci-cd-flow-go.png)

## Deployed infrastructure
![Deployed infrastructure](docs/deployed-infra-go.png)

## Design decisions

### Docker
- **Multi-stage build, bare `alpine:3.25` final stage**: only the `node` binary is copied from `node:24-alpine3.25`, which drops npm, yarn and corepack (~30 MB). Both stages use the same Alpine version so the binary finds matching system libraries; `libstdc++` is the only package added.
- **`npm ci --omit=dev --omit=peer`**: dev tools stay out, and `--omit=peer` drops TypeScript, which `eslint-plugin-jest` pulls in as a peer dependency.
- **`.dockerignore` and explicit `COPY`**: `node_modules`, `.env` and `.aws` stay out of the build context, and only the app files are copied into the image.
- **`USER nobody`**: the app needs no root rights, so a compromised process gets none. The app files stay owned by root, so it cannot change them either.
- **`initProcessEnabled` on ECS**: Node running as PID 1 ignores SIGTERM (the app has no handler), so each task would wait the full stop timeout (30 s) before being killed. An init process forwards the signal and tasks stop in about a second.

### CI/CD
- **CD reuses CI (`workflow_call`)**: `master` is deployed only after the same lint, tests and build pass.
- **Trivy reports but does not block**: the dependency versions are kept on purpose, so known CVEs are shown in a PR comment instead of failing every build. The action is pinned to a commit SHA so a moved tag cannot change what runs.
- **OIDC instead of AWS keys**: no long-lived secret in GitHub. The role trusts only the `master` branch of this repository, matched by owner and repository IDs, so a repository re-created under the same name cannot use it. It can push only to its ECR repository and update only its ECS service.
- **Rollback**: the ECS deployment circuit breaker rolls back a failing release. After a rollback the service is stable again, so an extra step compares the live task definition with the new one and fails the workflow.

### Infrastructure
- **ECS Fargate behind an ALB**: no servers to patch. 2 tasks minimum across 2 availability zones, so one task or zone can fail.
- **Target tracking on average CPU (50%), 2–4 tasks**: scales out faster (60 s cooldown) than it scales in (120 s).
- **Public subnets, no NAT gateway**: saves a NAT gateway (~1.4 USD/day in ap-southeast-1). Tasks get public IPs to pull images, but their security group accepts traffic only from the load balancer. In production: private subnets with NAT or VPC endpoints.
- **HTTP only**: HTTPS needs a certificate for a domain, and this deployment uses the ALB's own DNS name. With a domain: an ACM certificate, a 443 listener and a redirect from port 80.
- **Terraform ignores `task_definition` and `desired_count`**: CD and autoscaling own those values, and `terraform apply` would otherwise revert them. The first task definition points at a `:latest` tag that is never pushed, so the service has no running task until the first CD run.
- **Terraform modules (network, alb, ecs, github-oidc)**: each part can be read on its own. `terraform test` with a mocked AWS provider checks the wiring and the 2-AZ rule without creating anything. State is local; a team setup would use an S3 backend with locking.

## Deploy
1. `terraform -chdir=infra init && terraform -chdir=infra apply`
2. Set the repository variable `AWS_ROLE_ARN` to the `github_deploy_role_arn` output. In another repository, set `github_repo` to `owner@<owner id>/repo@<repo id>`, the format GitHub uses in the OIDC token.
3. Push to `master`. The app is served at the `app_url` output.
4. `terraform -chdir=infra destroy` removes everything.

# Golden Owl DevOps Internship - Technical Test
At Golden Owl, we believe in treating infrastructure as code and automating resource provisioning to the fullest extent possible. 

In this technical test, we challenge you to create a robust CI build pipeline using GitHub Actions. You have the freedom to complete this test in your local environment.

## Your Mission 🌟
Your mission, should you choose to accept it, is to build a CI/CD pipeline and deploy the application by:
1. Forking this repository to your personal GitHub account.
2. Dockerizing a Node.js application, keeping the image **as lightweight as possible** (Please state the final image size in your repository's README so we can see the result of your optimization).
3. Establishing an automated CI/CD build process using GitHub Actions workflow and a container registry service such as DockerHub or Amazon Elastic Container Registry (ECR) or similar services.
4. Initiating CI tests automatically when changes are pushed to the feature branch on GitHub.
5. Utilizing GitHub Actions for Continuous Deployment (CD) to deploy the application to major cloud providers like AWS EC2, AWS ECS or Google Cloud (please submit the deployment link).
6. Deploying the application behind a **load balancer** with **auto scaling** enabled.
7. Provisioning **all cloud infrastructure using Infrastructure as Code (IaC)** such as Terraform, AWS CloudFormation, AWS CDK, or Pulumi. Resources created manually through the cloud console will not be accepted. 
8. Providing a **visual flow diagram** of your workflow and architecture, **created by you without the use of AI** (see [Visual Flow Diagram](#visual-flow-diagram-required-) below).

## Visual Flow Diagram (Required) 🎨
A `visual flow diagram` is **mandatory** for this test. It must illustrate the sequence of tasks you performed and the architecture you deployed, including:
- The CI/CD flow
- The deployed application's infrastructure

**The diagram must be created manually by you and must not be generated by AI.** This means no AI image generators and no AI tools that produce a diagram from a text prompt or from your code. 

Reference tools for creating visual flow diagrams:
- https://www.drawio.com/
- https://excalidraw.com/
- https://www.eraser.io/

## The Bigger Picture 🌏
This test is designed to evaluate your ability to implement modern automated infrastructure practices while demonstrating a basic understanding of Docker. In your solution, we encourage you to prioritize readability, maintainability, and the principles of DevOps.

## How We Evaluate 🎯
| Area | Weight |
|---|---|
| CI/CD pipeline (tests on push, build, push to registry, deploy) | 25% |
| Deployment works behind a load balancer with a real auto scaling policy | 25% |
| Visual flow diagram (accurate, manually created) | 20% |
| Infrastructure as code / repo quality / commit history | 20% |
| Docker image optimization (size, multi-stage, non-root, .dockerignore) | 10% |

## Bonus (Optional) ⭐
- Image vulnerability scan in CI (e.g. Trivy)
- HTTPS on the load balancer
- Automatic rollback on failed deployment
- Infrastructure defined with Terraform

## Submission Guidelines 📬
Your solution should be showcased in a public GitHub repository. We encourage you to commit early and often. We prefer to see a history of iterative progress rather than a single massive push. 

Your submission must include:
- The URL of your public GitHub repository
- The deployment link of your running application
- The visual flow diagram (manually created, not AI-generated)
- The final Docker image size

When you've completed the assignment, kindly share these with us.

## Running the Node.js Application Locally 🏃‍♂️
This is a Node.js application, and running it locally is straightforward:
- Navigate to the `src` directory by executing `cd src`.
- Install the project's dependencies listed in the package.json file by running `npm i`.
- Execute `npm test` to run the application's tests.
- Start the HTTP server with `npm start`.

You can test it using the following command:
```shell
curl localhost:3000
```
You should receive the following response:
```json
{"message":"Welcome warriors to Golden Owl!"}
```

Are you ready to embark on this DevOps journey with us? 🚀 Best of luck with your assignment! 🌟