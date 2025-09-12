terraform {
  required_version = ">= 1.1.0"
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = ">= 1.33.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 3.0.0"
    }
    null = {
      source = "hashicorp/null"
    }
  }
}

provider "hcloud" {
  token = var.hcloud_token
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "hcloud_ssh_key" "deployer" {
  name       = var.ssh_key_name
  public_key = var.ssh_public_key
}

resource "hcloud_server" "node" {
  name        = var.server_name
  server_type = var.server_type
  image       = var.image
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.deployer.id]
  user_data   = templatefile("${path.module}/cloudinit.tpl", { ssh_user = var.ssh_user, ssh_authorized_key = chomp(var.ssh_public_key) })
  labels = {
    "managed-by" = "terraform"
  }
}

data "cloudflare_zone" "zone" {
  zone_id = var.cloudflare_zone
}

resource "cloudflare_dns_record" "www" {
  zone_id = data.cloudflare_zone.zone.id
  name    = var.domain_name
  content   = hcloud_server.node.ipv4_address
  type    = "A"
  ttl     = 120
  proxied = true
}