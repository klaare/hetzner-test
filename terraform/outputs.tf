output "public_ip" {
  description = "Public IPv4 address of the created server"
  value       = hcloud_server.node.ipv4_address
}

output "domain" {
  description = "Configured domain name pointing to the server"
  value       = cloudflare_dns_record.www.name
}
