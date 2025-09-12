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

# variable "hcloud_token" {
#     sensitive = true
# }

provider "hcloud" {
  token = var.hcloud_token
}

# variable "cloudflare_api_token" {
#     sensitive = true
# }

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "hcloud_ssh_key" "deployer" {
  name       = var.ssh_key_name
  public_key = var.ssh_public_key_path
}

resource "hcloud_server" "node" {
  name        = var.server_name
  server_type = var.server_type
  image       = var.image
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.deployer.id]
  user_data   = templatefile("${path.module}/cloudinit.tpl", { ssh_user = var.ssh_user, ssh_authorized_key = chomp(file(var.ssh_public_key_path)) })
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

resource "null_resource" "ansible" {
  depends_on = [cloudflare_dns_record.www]

  triggers = {
    ip = hcloud_server.node.ipv4_address
  }

  provisioner "local-exec" {
    interpreter = ["bash", "-c"]
    command     = "DOMAIN=${var.domain_name} CERTBOT_EMAIL=${var.certbot_email} ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i ${hcloud_server.node.ipv4_address}, -u ${var.ssh_user} --private-key ${var.ssh_private_key_path} ${path.module}/ansible/playbook.yml"
  }
}
