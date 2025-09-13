#cloud-config

ssh_pwauth: false
timezone: Etc/Utc

users:
  - name: ${ssh_user}
    gecos: Deployer
    groups: users,admin,sudo
    sudo: ALL=(ALL) NOPASSWD:ALL
    shell: /bin/bash
    lock_passwd: true
    ssh_authorized_keys:
      - ${ssh_authorized_key}

swap:
  filename: /swapfile
  size: auto

package_update: true
package_upgrade: true

packages:
  - fail2ban
  - ncdu
  - unzip
  - zip

runcmd:
  - [ sh, -c, "printf '[sshd]\nenabled = true\nport = ssh, 2222\nbanaction = iptables-multiport' > /etc/fail2ban/jail.local" ]
  - [ systemctl, enable, fail2ban ]
  - [ service, ssh, restart]