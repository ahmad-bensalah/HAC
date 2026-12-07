output "nodes" {
  description = "VM name => IP and Proxmox VM id."
  value = {
    for k, vm in proxmox_virtual_environment_vm.node : k => {
      ip    = var.nodes[k].ip
      vm_id = vm.vm_id
    }
  }
}

output "web_uis" {
  description = "Web UIs on master (once the cluster is started)."
  value = {
    hdfs  = "http://${var.nodes["master"].ip}:9870"
    yarn  = "http://${var.nodes["master"].ip}:8088"
    hive  = "http://${var.nodes["master"].ip}:10002"
    hbase = "http://${var.nodes["master"].ip}:16010"
  }
}

output "next_step" {
  description = "Command to provision the cluster with Ansible."
  value       = "cd ../ansible && ansible-playbook -i inventory.proxmox.ini site.yml"
}
