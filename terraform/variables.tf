variable "hcloud_token" {
  description = "Hetzner Cloud API token. You can also set HETZNER_TOKEN env var and leave this blank."
  type        = string
  sensitive   = true
  default     = ""
}

variable "cloudflare_api_token" {
  description = "Cloudflare API token with DNS edit permissions (zone:edit)."
  type        = string
  sensitive   = true
  default     = ""
}

variable "cloudflare_zone" {
  description = "Cloudflare zone name (example.com)."
  type        = string
}

variable "domain_name" {
  description = "FQDN to create (eg. server.example.com)."
  type        = string
}

variable "certbot_email" {
  description = "Email address used for Let's Encrypt registration."
  type        = string
  default     = ""
}

variable "server_name" {
  description = "Hetzner server name"
  type        = string
  default     = "terraform-node"
}

variable "server_type" {
  description = "Hetzner server type (eg. cx11)."
  type        = string
  default     = "cx21"
}

variable "image" {
  description = "Server image"
  type        = string
  default     = "ubuntu-24.04"
}

variable "location" {
  description = "Hetzner location/zone"
  type        = string
  default     = "nbg1"
}

variable "ssh_key_name" {
  description = "Name to register the public key in Hetzner Cloud"
  type        = string
  default     = "terraform-deployer-key"
}

variable "ssh_public_key_path" {
  description = "Local path to the public SSH key to upload to Hetzner (id_rsa.pub)"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "ssh_public_key" {
    description = "public SSH key as text"
    type = "string"
}

variable "ssh_private_key_path" {
  description = "Local path to the private SSH key used by Ansible"
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "ssh_private_key" {
    description = "SSH private key as text"
    type = "string"
    default = ""
}

variable "ssh_user" {
  description = "Username created on the server and used by Ansible"
  type        = string
  default     = "ubuntu"
}
