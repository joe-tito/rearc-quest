module "ecs_cluster" {
  source  = "terraform-aws-modules/ecs/aws//modules/cluster"
  version = "~> 7.8"

  name = var.project_name
}

module "ecs_service" {
  source  = "terraform-aws-modules/ecs/aws//modules/service"
  version = "~> 7.8"

  name        = var.project_name
  cluster_arn = module.ecs_cluster.arn

  cpu                = 256
  memory             = 512
  desired_count      = 1
  enable_autoscaling = false

  deployment_circuit_breaker = {
    enable   = true
    rollback = true
  }

  # The quest binaries need no AWS access, so the task gets no IAM role (only the execution role that pulls the image)
  create_tasks_iam_role = false

  container_definitions = {
    app = {
      # Built and pushed by .github/workflows/deploy.yml, which then forces a new deployment of this same tag
      image     = "${module.ecr.repository_url}:latest"
      essential = true

      user                   = "1000:1000"
      readonlyRootFilesystem = true
      linuxParameters = {
        capabilities = {
          drop = ["ALL"]
        }
      }

      portMappings = [
        {
          name          = "http"
          containerPort = 3000
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "SECRET_WORD"
          value = var.secret_word
        }
      ]
    }
  }

  load_balancer = {
    app = {
      target_group_arn = module.alb.target_groups["app"].arn
      container_name   = "app"
      container_port   = 3000
    }
  }

  subnet_ids = module.vpc.private_subnets

  security_group_ingress_rules = {
    alb = {
      description                  = "App port from the load balancer only"
      from_port                    = 3000
      to_port                      = 3000
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.alb.security_group_id
    }
  }
  # No internet egress: HTTPS only to the VPC endpoints (ECR, CloudWatch Logs) and the S3 gateway (image layers)
  security_group_egress_rules = {
    vpc_endpoints = {
      description                  = "ECR API, ECR registry and CloudWatch Logs interface endpoints"
      from_port                    = 443
      to_port                      = 443
      ip_protocol                  = "tcp"
      referenced_security_group_id = module.vpc_endpoints.security_group_id
    }
    s3 = {
      description    = "ECR image layers via the S3 gateway endpoint"
      from_port      = 443
      to_port        = 443
      ip_protocol    = "tcp"
      prefix_list_id = module.vpc_endpoints.endpoints["s3"].prefix_list_id
    }
  }
}
