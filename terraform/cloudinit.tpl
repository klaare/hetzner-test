#cloudconfig
autoinstall:
  version: 1
  locale: en_US
  keyboard:
    layout: us
  ssh:
    install-server: true
    allow-pw: false
    disable_root: true
    ssh_quiet_keygen: true
    allow_public_ssh_keys: true
  packages:
    - sudo
  storage:
    layout:
      name: direct
    swap:
      filename: /swapfile
      size: auto
  user-data:
    runcmd:
      - [ sh, -c, "mkdir -p /home/${ssh_user}/.ssh && chown -R ${ssh_user}:${ssh_user} /home/${ssh_user}/.ssh" ]
      - [ sh, -c, "usermod -aG sudo ${ssh_user} || true" ]
    package_update: true
    package_upgrade: true
    timezone: Etc/Utc
    users:
      - name: ${ssh_user}
        gecos: Deployer
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${ssh_authorized_key}