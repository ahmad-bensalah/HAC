# One VM per entry of var.nodes, cloned from an Ubuntu 22.04 cloud-init template.
# Same 3 nodes as the old Vagrant setup: static IPs, SSH key access.

resource "proxmox_virtual_environment_vm" "node" {
  for_each = var.nodes

  name        = each.key
  description = "Hadoop lab - ${each.value.role} (managed by Terraform)"
  tags        = ["hadoop-lab", each.value.role]
  node_name   = var.proxmox_node
  vm_id       = each.value.vm_id

  on_boot = true
  started = true

  clone {
    vm_id     = var.template_vm_id
    node_name = var.template_node
    full      = true
  }

  agent {
    enabled = var.qemu_agent
  }

  cpu {
    cores = each.value.cpu
    type  = var.cpu_type
  }

  memory {
    dedicated = each.value.ram
  }

  # Resizes the template's boot disk (the Hadoop/HBase/Kafka/JanusGraph
  # downloads and HDFS data need more than the 2-3 GB of the cloud image).
  disk {
    datastore_id = var.datastore
    interface    = var.disk_interface
    size         = each.value.disk
    discard      = "on"
  }

  network_device {
    bridge = var.bridge
  }

  operating_system {
    type = "l26"
  }

  # Ubuntu cloud images need a serial console.
  serial_device {}

  initialization {
    datastore_id = var.datastore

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
      keys     = [trimspace(file(pathexpand(var.ssh_public_key_path)))]
    }
  }
}
