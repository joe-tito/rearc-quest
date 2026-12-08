output "alb_dns_name" {
  value = module.alb.dns_name
}

output "name_servers" {
  description = "Set these as the custom name servers for the domain at the registrar"
  value       = module.zone.name_servers
}

output "url" {
  value = "https://${var.domain_name}"
}

