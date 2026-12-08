module "zone" {
  source  = "terraform-aws-modules/route53/aws"
  version = "~> 6.5"

  name    = var.domain_name
  comment = "${var.project_name} public zone"

  records = {
    apex = {
      full_name = var.domain_name
      type      = "A"
      alias = {
        name    = module.alb.dns_name
        zone_id = module.alb.zone_id
      }
    }
    www = {
      type = "A"
      alias = {
        name    = module.alb.dns_name
        zone_id = module.alb.zone_id
      }
    }
  }
}

# Validation only completes once the registrar (GoDaddy) delegates to the zone's name servers
module "acm" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 6.3"

  domain_name               = var.domain_name
  subject_alternative_names = ["www.${var.domain_name}"]
  zone_id                   = module.zone.id
  validation_method         = "DNS"
  validation_timeout        = "2h"
}

output "name_servers" {
  description = "Set these as the custom name servers for the domain at the registrar"
  value       = module.zone.name_servers
}

output "url" {
  value = "https://${var.domain_name}"
}
