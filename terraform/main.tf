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
    ansible = {
      version = "~> 1.3.0"
      source  = "ansible/ansible"
    }
    null = {
      source  = "hashicorp/null"
      version = ">= 3.2.0"
    }
  }
}

resource "hcloud_ssh_key" "default" {
  name       = var.ssh_key_name
  public_key = var.ssh_public_key
  labels = {
    "managed-by" = "terraform"
  }
}

resource "hcloud_server" "web01" {
  name        = var.server_name
  server_type = var.server_type
  image       = var.image
  datacenter    = var.datacenter
  placement_group_id = 0
  keep_disk = true
  backups = false
  firewall_ids = [hcloud_firewall.firewall.id]
  ssh_keys = [hcloud_ssh_key.default.id]
  user_data = templatefile("${path.module}/cloudinit.tpl", {
     ssh_user = var.ssh_user,
     ssh_authorized_key = chomp(var.ssh_public_key)
  })
  labels = {
    "managed-by" = "terraform"
  }

  connection {
    type        = "ssh"
    host        = self.ipv4_address
    user        = var.ssh_user
    private_key = var.ssh_private_key
    timeout     = "2m"
  }

  provisioner "remote-exec" {
    inline = [
      "set -eux",
      "for i in $(seq 1 40); do if [ -f /var/lib/cloud/instance/boot-finished ]; then break; fi; sleep 3; done",
    ]
  }

#   provisioner "local-exec" {
#     command = <<EOT
# bash -eux -c '
# cat > /tmp/terraform_ansible_key <<'KEY'
# ${var.ssh_private_key}
# KEY
# chmod 600 /tmp/terraform_ansible_key
# ANSIBLE_ROLES_PATH=./ansible/roles ansible-galaxy install -r ./ansible/requirements.yml -p ./ansible/roles || true
# ANSIBLE_COLLECTIONS_PATHS=./ansible/collections ansible-galaxy collection install -r ./ansible/requirements.yml -p ./ansible/collections || true
# ANSIBLE_ROLES_PATH=./ansible/roles \
# ANSIBLE_COLLECTIONS_PATHS=./ansible/collections \
# ANSIBLE_HOST_KEY_CHECKING=False \
# ANSIBLE_ALLOW_BROKEN_CONDITIONALS=True \
# ansible-playbook -i "${self.ipv4_address}," \
#   -u ${var.ssh_user} \
#   --private-key /tmp/terraform_ansible_key \
#   ./ansible/playbook.yml \
#   --extra-vars "certbot_email=${var.certbot_email} domain_name=${var.domain_name} ssh_user=${var.ssh_user}" \
#   --ssh-common-args="-o StrictHostKeyChecking=accept-new"
# ansible-playbook -i "${self.ipv4_address}," \
#   -u ${var.ssh_user} \
#   --private-key /tmp/terraform_ansible_key \
#   ./ansible/hardening.yml \
#   --extra-vars "certbot_email=${var.certbot_email} domain_name=${var.domain_name} ssh_user=${var.ssh_user}" \
#   --ssh-common-args="-o StrictHostKeyChecking=accept-new"
# rm -f /tmp/terraform_ansible_key
# '
# EOT
#   }
}

