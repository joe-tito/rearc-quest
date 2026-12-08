module "github_oidc_provider" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-oidc-provider"
  version = "~> 6.12"

  # Only one GitHub OIDC provider can exist per account
  create = var.create_github_oidc_provider
}

# Assumed by .github/workflows/deploy.yml; ARNs are built from names so this exists before the Lambda does
module "github_deploy_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "~> 6.12"

  name            = "${var.project_name}-github-deploy"
  use_name_prefix = false

  enable_github_oidc = true
  oidc_subjects      = ["${var.github_repository}:ref:refs/heads/main"]

  create_inline_policy = true
  inline_policy_permissions = {
    EcrAuth = {
      actions   = ["ecr:GetAuthorizationToken"]
      resources = ["*"]
    }
    EcrPush = {
      actions = [
        "ecr:BatchCheckLayerAvailability",
        "ecr:BatchGetImage",
        "ecr:CompleteLayerUpload",
        "ecr:GetDownloadUrlForLayer",
        "ecr:InitiateLayerUpload",
        "ecr:PutImage",
        "ecr:UploadLayerPart",
      ]
      resources = [module.ecr.repository_arn]
    }
    LambdaDeploy = {
      actions = [
        "lambda:GetFunction",
        "lambda:GetFunctionConfiguration",
        "lambda:UpdateFunctionCode",
      ]
      resources = ["arn:aws:lambda:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:function:${var.project_name}-lambda"]
    }
  }

  depends_on = [module.github_oidc_provider]
}
