# Joe Tito - Rearc Quest
My solution to the Rearc cloud quest (quest version `1.3.0`), live at [https://zoobl.com](https://zoobl.com). The Node.js app runs as a hardened container on AWS ECS Fargate in private subnets, behind an HTTPS Application Load Balancer with an ACM certificate and Route 53 DNS. All infrastructure is Terraform (run through Spacelift), and every push to `main` builds the image, pushes it to ECR, and redeploys the service via GitHub Actions. See the [screenshots](screenshots/) of each passing check.

## Architecture
![Architecture](images/architecture.png)

## How to deploy and run
**Prerequisites:** an AWS account, Terraform 1.2+ (or a Spacelift stack with `infra/` as its project root), a domain you control, and this repo on GitHub with Actions enabled.

1. **Set the variables** in `infra/variables.tf` (or as `TF_VAR_*` / Spacelift environment variables): `domain_name`, `project_name`, and leave `secret_word` empty for now.
2. **Create the DNS zone and delegate the domain:**
   ```bash
   cd infra && terraform init
   terraform apply -target=module.zone
   terraform output name_servers
   ```
   Set those name servers at your registrar. The ACM certificate can't validate until this has propagated.
3. **Create the rest of the infrastructure:** `terraform apply`. Tasks won't start until an image has been pushed in the next step.
4. **Set up the GitHub deploy role:** create an IAM role trusted by GitHub's OIDC provider for this repo's `main` branch. Newer repos use an ID-based subject, e.g. `repo:joe-tito@1027620/rearc-quest@1488676393:ref:refs/heads/main`. Give it ECR push on the repository (plus `ecr:GetAuthorizationToken`) and `ecs:DescribeServices` / `ecs:UpdateService` on the service. Save its ARN as the repo variable `AWS_DEPLOY_ROLE_ARN`.
5. **Deploy the app:** push to `main` or run the `deploy` workflow manually. It builds the image, pushes it to ECR, and rolls the ECS service.
6. **Set the secret word:** open `https://<domain>/`, set `secret_word` to the word shown, and run `terraform apply` again. Repeat whenever the word rotates.

**Run locally:**
```bash
docker build -t rearc-quest .
docker run --rm -p 3000:3000 -e SECRET_WORD=<word> rearc-quest
```

## Tools and tech used
- GitHub for version control and pipelines
- Spacelift.io to manage Terraform state and run applies
- AWS for cloud infrastructure
- Cursor running Claude Opus 5.5 High
- GoDaddy for the zoobl.com domain, instead of AWS-generated URLs

## Things I would do if I had more time
- **Separate infrastructure repository**: Store the Terraform in its own repository, apart from the application code. This lets us separate permissions, control access, have independent release cycles, and keep application-only changes from triggering infrastructure runs (and vice versa).
- **Separate AWS account**: This was deployed in an existing AWS account that holds side projects of mine. While I did separate the resources into a new VPC, ideally I would put it in a completely separate account.
- **Additional GitHub Actions**: With more time, I would create additional GitHub Actions that run on pull requests to do things like:
  - Run `terraform fmt` to format the Terraform and commit the changes to the PR for consistency.
  - Run `terraform validate` to ensure that the Terraform is valid.
  - Run `terraform plan` to show what changes would be made once the PR is merged.
  - Run SAST, linting, and security scanning.
- **Docker image**: Use a smaller, more stripped-down base image to reduce image size and deploy time.
- **Deploy by SHA**: Deploy using the commit SHA image tag instead of `latest`.
- **Add a WAF**: Put a WAF in front of the application for increased security.
- **Set up monitoring**: Set up monitoring (e.g., Datadog) to catch and alert on errors and unhealthy targets.

## AI Usage
### Prompts Ran
Here are some of the larger prompts I gave Opus while building this project, for transparency:
- Build a Dockerfile to run from the latest Node image available. It should copy the src and bin directories into the image. Analyze 000.js to determine where files should be placed on the image so they can be executed properly at runtime.
- In the networking.tf file, use the AWS VPC TF module to create a new isolated network for this project. We will be load balancing the app, so we need to configure at least 2 private/public subnets. In the main.tf file, use the AWS ECS TF module to create a new ECS cluster and Fargate service running the app's container. Place the service in the private subnets. In networking.tf, use the AWS ALB TF module to create a new application load balancer in the public subnets that routes to the internal ECS service. The load balancer should be HTTPS.
- Update the DNS records to use the domain zoobl.com to front the ECS service. I will point the name servers of this domain from GoDaddy to Route 53.
- Add an ecr.tf and create an Elastic Container Registry where we can store and pull images for this ECS service.
- Create a GitHub Action called deploy.yml. When new work is committed to main, this action should trigger. It should build the Docker image, connect to AWS and push the image to ECR, then use that image to deploy the ECS service.
- Draw an AWS architecture diagram using standard AWS colors / icons and put it into an /images directory. Add this image to the README.md file under a heading called Architecture.

### How AI helped
- Read `000.js` to work out where the binaries had to live in the image, and analyzed the closed-source binaries to learn how the AWS and Docker checks detect their environment.
- Wrote the first drafts of the Terraform, Dockerfile, and GitHub Actions workflow, which I then reviewed and adjusted.
- Debugged deploy failures (OIDC trust policy, ECR permissions) from the error output.
- Hardened the deployment to match the quest's guidance and drew the architecture diagram.

### What AI got wrong
- It did not account for GitHub's newer format for repository IDs in OIDC tokens, so assuming the role failed until the trust policy was fixed.
- The architecture diagram took several rounds of iterating to be accurate and look good

## Screenshots

### [https://zoobl.com](https://zoobl.com)
![Index page](screenshots/home.png)

### [https://zoobl.com/docker](https://zoobl.com/docker)
![Docker check](screenshots/docker.png)

### [https://zoobl.com/secret_word](https://zoobl.com/secret_word)
![Secret word check](screenshots/secret-word.png)

### [https://zoobl.com/loadbalanced](https://zoobl.com/loadbalanced)
![Load balancer check](screenshots/lb.png)

### [https://zoobl.com/tls](https://zoobl.com/tls)
![TLS check](screenshots/tls.png)
