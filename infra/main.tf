# module "lambda_function" {
#   source  = "terraform-aws-modules/lambda/aws"
#   version = "~> 8.13"

#   function_name = "${var.project_name}-lambda"
#   description   = "${var.project_name} lambda function"
#   runtime       = "nodejs26.x"
#   architectures = ["x86_64"]
#   memory_size   = 512
#   timeout       = 30

#   # Lambda Web Adapter runs the unmodified Express app (src/000.js) behind the Lambda runtime
#   handler = "run.sh"
#   layers  = ["arn:aws:lambda:${data.aws_region.current.region}:753240598075:layer:LambdaAdapterLayerX86:30"]

#   environment_variables = {
#     AWS_LAMBDA_EXEC_WRAPPER          = "/opt/bootstrap"
#     AWS_LWA_PORT                     = "3000"
#     AWS_LWA_READINESS_CHECK_PROTOCOL = "tcp"
#   }

#   # Zip layout must mirror the Docker image: 000.js runs bin/00N relative to the working directory
#   source_path = [
#     {
#       path             = "${path.module}/.."
#       npm_requirements = true
#       patterns = [
#         "!.*",
#         "run\\.sh",
#         "package\\.json",
#         "src/.*",
#         "bin/.*",
#         "node_modules/.*",
#       ]
#     }
#   ]
#   trigger_on_package_timestamp = false

#   vpc_subnet_ids         = module.vpc.private_subnets
#   vpc_security_group_ids = [aws_security_group.lambda.id]
#   attach_network_policy  = true
# }

# resource "aws_security_group" "lambda" {
#   name        = "${var.project_name}-lambda"
#   description = "${var.project_name} lambda function"
#   vpc_id      = module.vpc.vpc_id
# }

# resource "aws_vpc_security_group_egress_rule" "lambda_all" {
#   security_group_id = aws_security_group.lambda.id
#   description       = "Outbound access via NAT gateway"
#   ip_protocol       = "-1"
#   cidr_ipv4         = "0.0.0.0/0"
# }
