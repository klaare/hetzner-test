output "server_id" {
  description = "ID of the created Hetzner server"
  value = hcloud_server.web01.id
}

output "public_ip" {
  description = "Public IPv4 address of the created server"
  value       = hcloud_server.web01.ipv4_address
}

output "domain" {
  description = "Configured domain name pointing to the server"
  value       = cloudflare_dns_record.base.name
}