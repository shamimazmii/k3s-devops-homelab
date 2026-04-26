output "node_ips" {
  description = "k3s VM IP addresses"
  value = {
    for key, node in var.k3s_nodes : key => node.ip
  }
}

output "control_plane_ip" {
  description = "First control-plane IP"
  value       = values(local.server_nodes)[0].ip
}

output "ansible_inventory_file" {
  description = "Generated Ansible inventory path"
  value       = local_file.ansible_inventory.filename
}

output "next_steps" {
  value = [
    "cd ../ansible",
    "ansible -i inventory.ini all -m ping",
    "ansible-playbook -i inventory.ini playbook.yml"
  ]
}
