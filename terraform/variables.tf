# ---------------------------------------------------------------------------
# Proxmox connection
# ---------------------------------------------------------------------------
variable "proxmox_endpoint" {
  description = "Proxmox API URL, e.g. https://proxmox.example.com:8006/. Null = use PROXMOX_VE_ENDPOINT."
  type        = string
  default     = null
}

variable "proxmox_api_token" {
  description = "API token as 'user@realm!tokenid=secret'. Null = use PROXMOX_VE_API_TOKEN."
  type        = string
  default     = null
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Skip TLS verification (true for the default self-signed Proxmox certificate)."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Where the VMs are created
# ---------------------------------------------------------------------------
variable "proxmox_node" {
  description = "Name of the Proxmox node that hosts the VMs (e.g. pve)."
  type        = string
}

variable "template_vm_id" {
  description = "VM id of the Ubuntu 22.04 cloud-init template to clone (see README)."
  type        = number
}

variable "template_node" {
  description = "Node that holds the template, if different from proxmox_node."
  type        = string
  default     = null
}

variable "datastore" {
  description = "Storage for VM disks and the cloud-init drive (e.g. local-lvm)."
  type        = string
  default     = "local-lvm"
}

variable "disk_interface" {
  description = "Disk interface of the template's boot disk (scsi0 or virtio0)."
  type        = string
  default     = "scsi0"
}

variable "bridge" {
  description = "Network bridge for the VMs."
  type        = string
  default     = "vmbr0"
}

variable "cpu_type" {
  description = "CPU type of the VMs (x86-64-v2-AES, host, ...)."
  type        = string
  default     = "x86-64-v2-AES"
}

variable "qemu_agent" {
  description = "Enable the QEMU guest agent. Only set true if the template has qemu-guest-agent installed, otherwise Terraform waits for it."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# Network (static IPs through cloud-init)
# ---------------------------------------------------------------------------
variable "cidr_prefix" {
  description = "Prefix length of the VM network (24 = 255.255.255.0)."
  type        = number
  default     = 24
}

variable "gateway" {
  description = "Default gateway of the VMs."
  type        = string
}

variable "dns_servers" {
  description = "DNS servers of the VMs."
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

# ---------------------------------------------------------------------------
# Access
# ---------------------------------------------------------------------------
variable "vm_user" {
  description = "User created by cloud-init; Ansible connects with it."
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key_path" {
  description = "Public key put on the VMs by cloud-init."
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ssh_private_key_path" {
  description = "Matching private key, written into the Ansible inventory (path only, never the key)."
  type        = string
  default     = "~/.ssh/id_ed25519"
}

# ---------------------------------------------------------------------------
# Cluster nodes
# The Ansible roles expect exactly these names: one "master" and
# datanodes named datanodeN. The first datanode is the HBase backup master.
# ---------------------------------------------------------------------------
variable "nodes" {
  description = "Cluster VMs: name => settings. vm_id null = next free id."
  type = map(object({
    role  = string # "master" or "datanode"
    ip    = string
    cpu   = number
    ram   = number # MB
    disk  = number # GB
    vm_id = optional(number)
  }))

  default = {
    master    = { role = "master", ip = "192.168.1.10", cpu = 3, ram = 4096, disk = 40 }
    datanode1 = { role = "datanode", ip = "192.168.1.12", cpu = 2, ram = 3072, disk = 40 }
    datanode2 = { role = "datanode", ip = "192.168.1.13", cpu = 2, ram = 3072, disk = 40 }
  }

  validation {
    condition     = contains(keys(var.nodes), "master") && try(var.nodes["master"].role, "") == "master"
    error_message = "There must be a node named \"master\" with role = \"master\" (the Ansible roles use this name)."
  }

  validation {
    condition     = alltrue([for k, n in var.nodes : contains(["master", "datanode"], n.role)])
    error_message = "role must be \"master\" or \"datanode\"."
  }

  validation {
    condition     = length([for k, n in var.nodes : k if n.role == "master"]) == 1
    error_message = "Exactly one node must have role = \"master\"."
  }

  validation {
    condition     = length([for k, n in var.nodes : k if n.role == "datanode"]) >= 2
    error_message = "At least 2 datanodes are needed (HDFS replication = 2, HBase backup master)."
  }
}
