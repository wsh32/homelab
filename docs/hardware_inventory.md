# Hardware Inventory

What hardware do I own that is part of my homelab?

## Compute
* Lenovo P620 ThinkStation
    * Nickname: metagross
    * Role: AI compute node
    * OS: Proxmox
    * CPU: AMD Threadripper 3975WX (32c/64t)
    * GPU: Nvidia RTX 6000 Ada, Nvidia Quadro P2200
    * RAM: 128GB ECC DDR4
    * Boot drive: 500GB SATA SSD
    * NVMe storage: 2x 2TB NVMe SSD

* Minisforum UM790 (Diglett)
    * Nickname: diglett
    * Role: Always on infra node
    * OS: Proxmox
    * CPU: AMD Ryzen 9 7940HS (8c/16t)
    * NIC: Realtek RTL8125BG 2.5GbE (Proxmox names it nic0)
    * RAM: 32GB DDR5
    * Boot drive: 512GB NVMe SSD

* AOOSTAR WTR Pro
    * Nickname: alakazam
    * Role: Onsite NAS
    * OS: TrueNAS
    * CPU: Ryzen 7 5825u
    * RAM: 32GB DDR4 SODIMM
    * Boot drive: 256GB SSD
    * HDD: 4x 8TB
    * SSD: 2x 2TB SSD

* XPS 8900
    * Nickname: ditto
    * Role: Offsite backup
    * OS: TrueNAS
    * CPU: i7-6700K
    * RAM: 32GB DDR4
    * Boot drive: 256GB NVMe SSD
    * HDD: 4x 8TB
    * NVMe storage: 2x 2TB NVMe

* Custom Build
    * Nickname: machamp
    * Role: Services node
    * OS: Proxmox
    * Motherboard: ASRock B550M Steel Legend (BIOS P3.90)
    * CPU: Ryzen 7 3700x (8c/16t)
    * NIC: Realtek RTL8125 2.5GbE (Proxmox names it nic0)
    * RAM: 128GB DDR4 (4x 32GB Corsair CMK64GX4M2D3600C18, run at 2133 with XMP off)
    * GPU: Nvidia RTX 3060 (`0000:06:00.0`, passed through to machamp-media)
    * NVMe storage: WD_BLACK SN7100, Samsung PM9A1/980 PRO

* Orange Pi Zero 3
    * Nickname: tbd
    * Role: NUT


## Networking
* Internet connection: Sonic 1g fiber
* Router: Eero
* 2.5g unmanaged switch

## Power
* UPS covers: machamp, alakazam, orange pi (orange pi must be on UPS to act as NUT server)

