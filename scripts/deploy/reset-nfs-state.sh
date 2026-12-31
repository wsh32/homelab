#!/usr/bin/env bash
# reset-nfs-state.sh -- wipe NFS service backups before a fresh homelab rebuild.
#
# Run this from alakazam-deploy (or any host with /mnt/nas mounted) BEFORE running
# ansible playbooks on a fresh Proxmox install. Media files (/mnt/nas/media) are
# never touched. Live data is on the VM disks and goes away with the VMs; this removes the
# backups that ansible would otherwise restore into the new ones.
#
# Usage:
#   ./scripts/deploy/reset-nfs-state.sh [--all] [service ...]
#
# Examples:
#   ./scripts/deploy/reset-nfs-state.sh --all          # wipe everything
#   ./scripts/deploy/reset-nfs-state.sh jellyfin qbittorrent

set -euo pipefail

NAS=/mnt/nas/docker

# Services whose entire config dir can be wiped (re-initialized by Ansible/arr-init).
RESETTABLE=(
  # machamp-media -- auth state or generated config that conflicts with fresh Infisical
  jellyfin
  bazarr
  prowlarr
  radarr
  sabnzbd
  sonarr
  seerr
  qbittorrent
  # diglett-dns -- stateless enough to rebuild
  adguardhome
  headplane
)

# Services intentionally excluded from --all (require careful handling):
#   step-ca          -- root CA; regenerating invalidates all existing certs
#   traefik/acme     -- ACME cert cache; losing it triggers re-issue (rate-limit risk)
#   headscale        -- node registrations; losing it deregisters all Tailscale nodes
#   postgres-backup  -- backup archive; not state to wipe
#   vaultwarden-backup -- backup archive; not state to wipe
#   authentik        -- user/OIDC config; rebuilt by infra.yml

usage() {
  echo "Usage: $0 [--all] [service ...]"
  echo "Resettable services: ${RESETTABLE[*]}"
  exit 1
}

[[ $# -eq 0 ]] && usage

if [[ "$1" == "--all" ]]; then
  targets=("${RESETTABLE[@]}")
else
  targets=("$@")
fi

echo "NFS base: $NAS"
echo ""

for svc in "${targets[@]}"; do
  # Extra guard: refuse to wipe excluded services even if named explicitly
  case "$svc" in
    step-ca|traefik|headscale|authentik|vaultwarden|backups|*-backup|*-backups)
      echo "SKIP  $svc -- excluded (requires manual handling)"
      continue
      ;;
  esac

  # restic repositories, Litestream replica, and the pre-migration live location
  found=false
  for dir in "$NAS"/backups/*/"$svc" "$NAS"/backups/*/"$svc-data" "$NAS/$svc-backup" "$NAS/$svc"; do
    [[ -d "$dir" ]] || continue
    found=true
    echo -n "WIPE  $dir ... "
    rm -rf "${dir:?}"
    echo "done"
  done
  $found || echo "SKIP  $svc -- nothing found"
done

echo ""
echo "Done. Re-run ansible playbooks to reinitialize wiped services."
