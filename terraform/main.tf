data "local_file" "ssh_public_key" {
  filename = pathexpand(var.ssh_public_key_path)
}

resource "proxmox_download_file" "ubuntu_cloud_image" {
  content_type = "iso"
  datastore_id = var.iso_datastore_id
  node_name    = var.proxmox_node_name
  url          = var.cloud_image_url
  file_name    = "ubuntu-24.04-server-cloudimg-amd64.img"
}

resource "proxmox_virtual_environment_vm" "k3s" {
  for_each = var.k3s_nodes

  name        = each.value.name
  description = "Managed by Terraform: k3s ${each.value.role} node"
  node_name   = var.proxmox_node_name
  vm_id       = each.value.vm_id

  tags    = ["terraform", "k3s", each.value.role]
  started = true
  on_boot = true

  agent {
    enabled = true
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  operating_system {
    type = "l26"
  }

  disk {
    datastore_id = var.vm_datastore_id
    file_id      = proxmox_download_file.ubuntu_cloud_image.id
    interface    = "scsi0"
    size         = each.value.disk
  }

  network_device {
    bridge = var.network_bridge
  }

  initialization {
    datastore_id = var.vm_datastore_id

    dns {
      servers = var.dns_servers
    }

    ip_config {
      ipv4 {
        address = "${each.value.ip}/${var.cidr_prefix}"
        gateway = var.gateway
      }
    }

    user_account {
      username = var.vm_user
      keys     = [trimspace(data.local_file.ssh_public_key.content)]
    }
  }

  serial_device {}
}

locals {
  server_nodes = {
    for key, node in var.k3s_nodes : key => node
    if node.role == "server"
  }

  agent_nodes = {
    for key, node in var.k3s_nodes : key => node
    if node.role == "agent"
  }
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    vm_user      = var.vm_user
    server_nodes = local.server_nodes
    agent_nodes  = local.agent_nodes
  })
  filename = "${path.module}/../ansible/inventory.ini"
}
