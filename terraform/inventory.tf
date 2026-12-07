# Writes ansible/inventory.proxmox.ini with the same groups as
# the old static inventory, so every playbook works unchanged:
#   cd ../ansible && ansible-playbook -i inventory.proxmox.ini site.yml

locals {
  # Order matters: ZooKeeper myid and Kafka broker.id follow it (master = 1).
  master_names   = sort([for k, n in var.nodes : k if n.role == "master"])
  datanode_names = sort([for k, n in var.nodes : k if n.role == "datanode"])
  all_names      = concat(local.master_names, local.datanode_names)
}

resource "local_file" "ansible_inventory" {
  filename        = "${path.module}/../ansible/inventory.proxmox.ini"
  file_permission = "0644"

  content = templatefile("${path.module}/templates/inventory.ini.tftpl", {
    nodes                = var.nodes
    masters              = local.master_names
    datanodes            = local.datanode_names
    all_nodes            = local.all_names
    backup_master        = local.datanode_names[0]
    vm_user              = var.vm_user
    ssh_private_key_path = var.ssh_private_key_path
  })

  # Write the inventory only once the VMs exist.
  depends_on = [proxmox_virtual_environment_vm.node]
}
