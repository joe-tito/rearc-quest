variable "project_name" {
  type    = string
  default = "rearc-project"
}

variable "domain_name" {
  type    = string
  default = "zoobl.com"
}

variable "github_repository" {
  description = "GitHub repository (owner/name) allowed to deploy via OIDC"
  type        = string
  default     = "joe-tito/rearc-quest"
}

variable "create_github_oidc_provider" {
  description = "Set to false if the account already has the token.actions.githubusercontent.com OIDC provider"
  type        = bool
  default     = true
}
