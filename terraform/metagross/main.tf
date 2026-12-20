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
  description   = "AI compute VM -- CUDA workloads (Quadro P2200 passthrough)"
  tags          = ["metagross", "ai", "gpu"]
  image_file_id = proxmox_download_file.ubuntu_2404.id

  cores        = 8
  memory_mb    = 32768
  disk_size_gb = 200

  ip_address           = "${local.vms["metagross-ai"].ip}/24"
  gateway              = local.loc.gateway
  dns_servers          = [local.loc.dns.primary, local.loc.dns.fallback]
  bridge_secondary     = "vmbr1"
  bridge_secondary_ip  = "${local.vms["metagross-ai"].bridge_ip}/24"
  ssh_public_key       = var.ssh_public_key
  vm_password          = var.vm_password
  timezone             = var.timezone

  machine          = "q35"
  hostpci_mappings = var.ai_gpu_mappings
  # Fill in ai_gpu_mappings in terraform.tfvars after creating the Proxmox
  # hardware mapping for quadro-p2200. See GPU passthrough section in docs/runbook.md.
}
