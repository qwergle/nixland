#!/usr/bin/env bash
# athena install.sh — guided, guarded auto-installer for this NixOS config. ⚓
# Runs on the installer ISO. Picks a disk, partitions (GPT: EFI + root),
# formats, mounts, locates the flake, regenerates hardware-config, installs.
#
# Usage:
#   sudo /etc/install.sh [--flake /path/to/nixland/nixos] [--disk /dev/nvme0n1] [--yes]
# Environment:
#   DRY_RUN=1  walk through everything, change nothing
set -euo pipefail

FLAKE="${FLAKE:-}"
DISK="${DISK:-}"
YES="${YES:-0}"
for arg in "$@"; do
  case "$arg" in
    --flake) FLAKE="${2:-}"; shift 2 ;;
    --disk)  DISK="${2:-}"; shift 2 ;;
    --yes)   YES=1; shift ;;
    *) echo "unknown arg: $arg" >&2; exit 1 ;;
  esac
  [ $# -gt 0 ] || break
done
DRY="${DRY_RUN:-0}"

confirm() { # confirm "message"
  if [ "$YES" = 1 ] || [ "$DRY" = 1 ]; then return 0; fi
  read -r -p "$1 [y/N] " ans
  [ "$ans" = "y" ] || [ "$ans" = "Y" ]
}

log() { echo "⚓ $*"; }
die() { echo "✗ $*" >&2; exit 1; }

[ "$(id -u)" = 0 ] || die "run as root (sudo /etc/install.sh)"

# ── 1. choose the target disk ───────────────────────────────────────────────
if [ -z "$DISK" ]; then
  log "available disks:"
  lsblk -dno NAME,SIZE,MODEL | grep -vE 'loop|sr0' || true
  read -r -p "target disk (e.g. /dev/nvme0n1): " DISK
fi
[ -b "$DISK" ] || die "$DISK is not a block device"
lsblk -dno NAME,SIZE,MODEL "$DISK"
confirm "WIPE $DISK COMPLETELY and install athena?" || die "aborted"

# ── 2. partition: GPT, 512M EFI (ef00), root = rest ─────────────────────────
PART="${DISK}p" # nvme0n1 → nvme0n1p1; sda → sda1
[ -e "${DISK}1" ] && ! [ -e "${DISK}p1" ] && PART="${DISK}"
log "partitioning $DISK (efi ${PART}1, root ${PART}2)"
if [ "$DRY" = 1 ]; then
  log "DRY: sgdisk --zap-all + new 1:0:+512M ef00, new 2:0:0 8300"
else
  sgdisk --zap-all "$DISK"
  sgdisk -n1:0:+512M -t1:ef00 -c1:BOOT "$DISK"
  sgdisk -n2:0:0    -t2:8300 -c2:nixos "$DISK"
  partprobe "$DISK" || true
  sleep 2
fi

# ── 3. format + mount ───────────────────────────────────────────────────────
log "formatting"
if [ "$DRY" = 1 ]; then
  log "DRY: mkfs.fat ${PART}1; mkfs.ext4 -L nixos ${PART}2; mount /mnt + /mnt/boot"
else
  mkfs.fat -F 32 -n BOOT "${PART}1"
  mkfs.ext4 -L nixos "${PART}2"
  mount /dev/disk/by-label/nixos /mnt
  mkdir -p /mnt/boot
  mount /dev/disk/by-label/BOOT /mnt/boot
fi

# ── 4. locate the flake (explicit arg → mounted USB → git) ──────────────────
if [ -z "$FLAKE" ]; then
  log "searching for nixland on removable media…"
  for m in /run/media/*/*; do
    [ -d "$m/nixland/nixos" ] && FLAKE="$m/nixland/nixos" && break
  done
fi
if [ -z "$FLAKE" ]; then
  die "flake not found — pass --flake /path/to/nixland/nixos (or git clone your config first)"
fi
[ -f "$FLAKE/flake.nix" ] || die "no flake.nix in $FLAKE"
log "using flake: $FLAKE"

# ── 5. official generate-config, then a VERIFIED sync into the flake ───────
log "generating hardware-configuration.nix (official step, writes /mnt/etc/nixos)"
if [ "$DRY" = 1 ]; then
  log "DRY: nixos-generate-config --root /mnt"
else
  nixos-generate-config --root /mnt
  # verify the UUIDs we just generated actually exist on the fresh partitions
  for uuid in $(grep -oE 'by-uuid/[0-9A-Za-z-]+' /mnt/etc/nixos/hardware-configuration.nix | cut -d/ -f2 | sort -u); do
    [ -e "/dev/disk/by-uuid/$uuid" ] || die "generated UUID $uuid does not exist — stop, do not install"
  done
  # official flake practice: keep the generated file inside the flake repo
  cp /mnt/etc/nixos/hardware-configuration.nix "$FLAKE/hardware-configuration.nix"
  grep -q "by-uuid" "$FLAKE/hardware-configuration.nix" || die "flake hardware-configuration.nix copy failed"
  log "hardware-configuration.nix synced + verified (UUIDs exist)"
fi

# ── 6. install from a clean copy of the flake (tmpfs — no exFAT, no USB) ────
if [ "$DRY" != 1 ]; then
  rm -rf /tmp/athena-flake && mkdir -p /tmp/athena-flake
  cp -r "$FLAKE"/. /tmp/athena-flake/nixos/
  INSTALL_FLAKE=/tmp/athena-flake/nixos
  log "flake copied to tmpfs: $INSTALL_FLAKE"
else
  INSTALL_FLAKE="$FLAKE"
fi
confirm "run nixos-install (flake $INSTALL_FLAKE#athena) now? (you will be prompted for the root password)" || die "aborted (disks mounted at /mnt if you want to continue manually)"
if [ "$DRY" = 1 ]; then
  log "DRY: nixos-install --flake $INSTALL_FLAKE#athena (prompts for root password)"
else
  # official behavior: nixos-install PROMPTS for the root password itself
  nixos-install --flake "$INSTALL_FLAKE#athena"
fi

# ── 7. VERIFY the bootloader actually landed (the UUID/boot saga's lesson) ──
log "verifying bootloader…"
if [ -d /sys/firmware/efi ]; then
  log "boot mode: UEFI ✓"
  [ -f /mnt/boot/EFI/systemd/systemd-bootx64.efi ] || log "✗ MISSING systemd-bootx64.efi — bootloader install failed silently"
  [ -n "$(ls /mnt/boot/loader/entries/ 2>/dev/null)" ] || log "✗ NO loader entries — system installed but no boot menu"
  log "entries:"; ls /mnt/boot/loader/entries/ 2>/dev/null | sed 's/^/    /'
  log "current profile: $(readlink -f /mnt/nix/var/nix/profiles/system 2>/dev/null)"
  log "if firmware still skips it:  efibootmgr --create --disk $DISK --part 1 --loader '\\EFI\\systemd\\systemd-bootx64.efi' --label NixOS"
else
  log "✗ boot mode is NOT UEFI — systemd-boot cannot work; reboot the ISO via its UEFI entry"
fi

log "done! reboot, then set passwords:  sudo passwd  &&  sudo passwd charlotte"
