module "lambda_function" {
  source  = "terraform-aws-modules/lambda/aws"
  version = "~> 8.13"

  function_name = "${var.project_name}-lambda"
  description   = "${var.project_name} lambda function"
  architectures = ["x86_64"]
  memory_size   = 512
  timeout       = 30

  # Image is built and pushed by .github/workflows/deploy.yml, which also redeploys this same tag;
  # the image must exist in ECR before this function can be created
  create_package = false
  package_type   = "Image"
  image_uri      = "${module.ecr.repository_url}:latest"

  vpc_subnet_ids         = module.vpc.private_subnets
  vpc_security_group_ids = [aws_security_group.lambda.id]
  attach_network_policy  = true
}

resource "aws_security_group" "lambda" {
  name        = "${var.project_name}-lambda"
  description = "${var.project_name} lambda function"
  vpc_id      = module.vpc.vpc_id
}

resource "aws_vpc_security_group_egress_rule" "lambda_all" {
  security_group_id = aws_security_group.lambda.id
  description       = "Outbound access via NAT gateway"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
