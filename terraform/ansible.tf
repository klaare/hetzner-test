locals {
  playbook_hash = filesha256("${path.module}/ansible/playbook.yml")
  hardening_playbook_hash = filesha256("${path.module}/ansible/hardening.yml")
}

resource "null_resource" "write_ansible_key" {
    triggers = {
      playbook_hash = local.playbook_hash
      hardening_playbook_hash = local.hardening_playbook_hash
    }

  provisioner "local-exec" {
    command = <<EOT
bash -eux -c '
umask 077
cat > /tmp/terraform_ansible_key <<'KEY'
${var.ssh_private_key}
KEY
chmod 600 /tmp/terraform_ansible_key
'
EOT
  }
  depends_on = [ hcloud_server.web01 ]
}

resource "ansible_host" "host" {
  name = hcloud_server.web01.ipv4_address
  variables = {
    ansible_user = var.ssh_user
    ansible_private_key_file = "/tmp/terraform_ansible_key"
    domain_name = var.domain_name
    ssh_user = var.ssh_user
    # ansible_ssh_common_args = "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o ServerAliveInterval=60"
  }
  depends_on = [hcloud_server.web01, null_resource.write_ansible_key]
}

resource "ansible_playbook" "playbook" {
  ansible_playbook_binary = "ansible-playbook"
  playbook  = "${path.module}/ansible/playbook.yml"
  name = ansible_host.host.name
  replayable = false
  verbosity = var.ansible_verbosity
  extra_vars = {
    ansible_hostname = ansible_host.host.name
    domain_name   = var.domain_name
    ssh_user = var.ssh_user
    ansible_user      = var.ssh_user
    ansible_private_key_file = "/tmp/terraform_ansible_key"
    ansible_ssh_host_key_checking  = var.ansible_ssh_host_key_checking
  }
  depends_on = [ansible_host.host]
}

resource "ansible_playbook" "hardening" {
  lifecycle {
    replace_triggered_by = [ 
        hcloud_server.web01.id,
        null_resource.write_ansible_key
     ]
  }
  ansible_playbook_binary = "ansible-playbook"
  playbook  = "${path.module}/ansible/hardening.yml"
  name = ansible_host.host.name
  replayable = false
  verbosity = var.ansible_verbosity
  extra_vars = {
    ansible_hostname = ansible_host.host.name
    domain_name   = var.domain_name
    ssh_user = var.ssh_user
    ansible_user      = var.ssh_user
    ansible_private_key_file = "/tmp/terraform_ansible_key"
    ansible_ssh_host_key_checking  = var.ansible_ssh_host_key_checking
  }

  depends_on = [ansible_playbook.playbook]
}

resource "null_resource" "cleanup" {
  depends_on = [ ansible_playbook.hardening, null_resource.write_ansible_key ]
  
  provisioner "local-exec" {
    command = "rm -f /tmp/terraform_ansible_key"
  }
}