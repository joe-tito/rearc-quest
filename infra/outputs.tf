output "name_servers" {
  description = "Set these as the custom name servers for the domain at the registrar"
  value       = module.zone.name_servers
}
