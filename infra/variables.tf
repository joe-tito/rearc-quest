variable "project_name" {
  type    = string
  default = "rearc-project"
}

variable "domain_name" {
  type    = string
  default = "zoobl.com"
}

variable "secret_word" {
  description = "SECRET_WORD injected into the container; take it from the deployed index page"
  type        = string
  default     = ""
}
