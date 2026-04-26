variable "proxmox_api_url" {
  description = "Proxmox API URL, example: https://192.168.1.10:8006/api2/json"
  type        = string
}

variable "proxmox_api_token" {
  description = "Proxmox API token in USER@REALM!TOKENID=SECRET format"
  type        = string
  sensitive   = true
}

variable "proxmox_tls_insecure" {
  description = "Set true for homelab self-signed Proxmox certificate"
  type        = bool
  default     = true
}

variable "proxmox_node_name" {
  description = "Proxmox node name, example: pve"
  type        = string
}

variable "proxmox_ssh_user" {
  description = "SSH user for Proxmox host, used by provider features that need SSH"
  type        = string
  default     = "root"
}

variable "iso_datastore_id" {
  description = "Datastore for downloaded cloud image, example: local"
  type        = string
  default     = "local"
}

variable "vm_datastore_id" {
  description = "Datastore for VM disks, example: local-lvm"
  type        = string
  default     = "local-lvm"
}

variable "network_bridge" {
  description = "Proxmox bridge name"
  type        = string
  default     = "vmbr0"
}

variable "cloud_image_url" {
  description = "Ubuntu cloud image URL"
  type        = string
  default     = "https://cloud-images.ubuntu.com/releases/24.04/release/ubuntu-24.04-server-cloudimg-amd64.img"
}

variable "vm_user" {
  description = "Linux user created by cloud-init"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key_path" {
  description = "Public SSH key path for cloud-init"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "gateway" {
  description = "Default gateway for VM network"
  type        = string
}

variable "cidr_prefix" {
  description = "CIDR prefix length, example: 24"
  type        = number
  default     = 24
}

variable "dns_servers" {
  description = "DNS servers used by cloud-init"
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "k3s_nodes" {
  description = "k3s node definitions"
  type = map(object({
    vm_id  = number
    name   = string
    ip     = string
    role   = string
    cores  = number
    memory = number
    disk   = number
  }))

  default = {
    cp1 = {
      vm_id  = 301
      name   = "k3s-cp-01"
      ip     = "192.168.1.31"
      role   = "server"
      cores  = 2
      memory = 2048
      disk   = 32
    }
    worker1 = {
      vm_id  = 302
      name   = "k3s-worker-01"
      ip     = "192.168.1.32"
      role   = "agent"
      cores  = 2
      memory = 2048
      disk   = 32
    }
  }
}
