output "name_servers" {
  description = "Set these as the custom name servers for the domain at the registrar"
  value       = module.zone.name_servers
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "github_deploy_role_arn" {
  description = "Set as the AWS_DEPLOY_ROLE_ARN variable in the GitHub repository"
  value       = module.github_deploy_role.arn
}
