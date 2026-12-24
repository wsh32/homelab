locals {
  node = "metagross"
  net  = yamldecode(file("${path.module}/../../network.yml"))
  loc  = local.net.locations.bryant
  vms  = local.loc.nodes[local.node].vms
}

# Download Ubuntu 24.04 (Noble) cloud image to Metagross once.
# Re-applying after first download is a no-op (overwrite = false).
resource "proxmox_download_file" "ubuntu_2404" {
  node_name    = local.node
  content_type = "iso"
  datastore_id = "local"

  url       = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
  file_name = "noble-server-cloudimg-amd64.img"

  overwrite = false
}


module "ai" {
  source = "../modules/proxmox-vm"

  node_name     = local.node
  vm_id         = local.vms["metagross-ai"].vm_id
  name          = "metagross-ai"
  description   = "AI compute VM -- Ollama LLM host (RTX 6000 Ada passthrough)"
  tags          = ["metagross", "ai", "gpu"]
  image_file_id = proxmox_download_file.ubuntu_2404.id

  cores        = 16
  memory_mb    = 65536  # pinned -- PCIe passthrough disables ballooning
  cpu_type     = "host"  # expose AVX2/AVX-512 for CPU-offloaded model layers
  disk_size_gb = 512
  datastore    = var.ai_disk_datastore

  ip_address           = "${local.vms["metagross-ai"].ip}/24"
  gateway              = local.loc.gateway
  dns_servers          = [local.loc.dns.primary, local.loc.dns.fallback]
  bridge_secondary     = "vmbr1"
  bridge_secondary_ip  = "${local.vms["metagross-ai"].bridge_ip}/24"
  ssh_public_key       = var.ssh_public_key
  vm_password          = var.vm_password
  timezone             = var.timezone

  machine          = "q35"
  bios             = "ovmf"  # required -- RTX 6000 Ada has a UEFI-only VBIOS
  hostpci_mappings = var.ai_gpu_mappings
  hostpci_rombar   = false   # rombar=0: on-card ROM hangs OVMF during POST
  hostpci_romfile  = "vbios-rtx6000ada.bin"  # dumped VBIOS at /usr/share/kvm/
  # Fill in ai_gpu_mappings in terraform.tfvars after creating the Proxmox
  # hardware mapping. See GPU passthrough section in docs/runbook.md.
}
