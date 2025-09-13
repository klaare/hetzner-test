resource "cloudflare_dns_record" "base" {
  zone_id = var.cloudflare_zone
  name    = var.domain_name
  content   = hcloud_server.web01.ipv4_address
  type    = "A"
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "wildcard" {
  zone_id = var.cloudflare_zone
  name    = "*.${var.domain_name}"
  content   = hcloud_server.web01.ipv4_address
  type    = "A"
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "basev6" {
  zone_id = var.cloudflare_zone
  name    = var.domain_name
  content   = hcloud_server.web01.ipv6_address
  type    = "AAAA"
  ttl     = 1
  proxied = true
}

resource "cloudflare_dns_record" "wildcardv6" {
  zone_id = var.cloudflare_zone
  name    = "*.${var.domain_name}"
  content   = hcloud_server.web01.ipv6_address
  type    = "AAAA"
  ttl     = 1
  proxied = true
}