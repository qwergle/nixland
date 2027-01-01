#!/usr/bin/env bash
# Guided NixOS installer for bell and athena. Everything that can fail cheaply is checked
# BEFORE the target disk is touched.
#
#   sudo install-nixland [--flake DIR] [--disk /dev/X] [--host NAME] [--dry-run] [--yes]
#
# --host   machine to set up (default: ask)
# --flake  the nixland folder, holding flake.nix (default: the copy on this stick, then
#          attached drives)
# --yes    skip confirmations; requires --disk and --host
set -euo pipefail

FLAKE="${FLAKE:-}"
DISK="${DISK:-}"
HOST="${HOST_ATTR:-}"
LOGIN_USER="${LOGIN_USER:-charlotte}"
YES="${YES:-0}"
DRY="${DRY_RUN:-0}"

SRC_MNT=/run/nixland-src
WORK=/tmp/nixland-flake
BUILTIN=/etc/nixland

log() { echo "==> $*"; }
warn() { echo "!!  $*" >&2; }
die() { echo "xx  $*" >&2; exit 1; }
need() { [ $# -ge 2 ] && [ -n "$2" ] || die "$1 needs a value"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --flake) need "$@"; FLAKE="$2"; shift 2 ;;
    --disk) need "$@"; DISK="$2"; shift 2 ;;
    --host) need "$@"; HOST="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --yes) YES=1; shift ;;
    -h | --help) echo "install-nixland [--flake DIR] [--disk /dev/X] [--host NAME] [--dry-run] [--yes]"; exit 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

confirm() {
  [ "$YES" = 1 ] && return 0
  [ "$DRY" = 1 ] && return 0
  local ans
  read -r -p "$1 [y/N] " ans
  [ "$ans" = y ] || [ "$ans" = Y ]
}

# Whole disk that a device or mounted path lives on (empty if none).
disk_of() {
  local dev="$1" name
  [ -b "$dev" ] || return 0
  name=$(lsblk -srnpo NAME,TYPE "$dev" | awk '$2 == "disk" { print $1; exit }')
  echo "$name"
}
disk_of_path() {
  local src
  src=$(findmnt -nvo SOURCE --target "$1" 2>/dev/null || true)
  disk_of "$src"
}

cleanup() { umount "$SRC_MNT" 2>/dev/null || true; }
trap cleanup EXIT

[ "$(id -u)" = 0 ] || die "run as root: sudo install-nixland"
[ "$YES" = 0 ] || [ -n "$DISK" ] || die "--yes requires --disk"
[ "$YES" = 0 ] || [ -n "$HOST" ] || die "--yes requires --host"
[ -d /sys/firmware/efi ] || die "not booted in UEFI mode; systemd-boot cannot be installed. Pick the stick's UEFI entry."

# ── 0. choose the machine ───────────────────────────────────────────────────
if [ -z "$HOST" ]; then
  read -r -p "machine to set up, bell or athena [bell]: " HOST
  HOST="${HOST:-bell}"
fi
[[ "$HOST" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] || die "invalid machine name: $HOST"

# ── 1. choose the disk ──────────────────────────────────────────────────────
if [ -z "$DISK" ]; then
  log "disks:"
  lsblk -dpno NAME,SIZE,TRAN,MODEL | grep -vE '^/dev/(loop|sr|zram|ram)' || true
  read -r -p "target disk (e.g. /dev/nvme0n1): " DISK
fi
[ -b "$DISK" ] || die "$DISK is not a block device"
DISK=$(readlink -f "$DISK")
[ "$(lsblk -dno TYPE "$DISK")" = disk ] || die "$DISK is not a whole disk"
LIVE_DISK=$(disk_of_path /iso)
[ "$DISK" != "$LIVE_DISK" ] || die "$DISK is the installer stick you booted from"

# nvme0n1 -> nvme0n1p1, sda -> sda1. Depends on the name only, so it is also
# right for a blank disk.
case "$DISK" in
  *[0-9]) PART="${DISK}p" ;;
  *) PART="$DISK" ;;
esac

# ── 2. find the config, copy it to RAM ──────────────────────────────────────
search_tree() {
  local root="$1" d
  for d in "$root"/nixland "$root"/home/*/nixland; do
    if [ -f "$d/flake.nix" ] && [ -d "$d/hosts/$HOST" ]; then echo "$d"; return 0; fi
  done
  return 1
}

if [ -z "$FLAKE" ] && [ -f "$BUILTIN/flake.nix" ] && [ -d "$BUILTIN/hosts/$HOST" ]; then
  FLAKE="$BUILTIN"
fi
if [ -z "$FLAKE" ]; then
  log "looking for nixland on attached drives"
  mkdir -p "$SRC_MNT"
  while read -r dev fstype; do
    case "$fstype" in vfat | exfat | ext4 | btrfs | xfs | ntfs) ;; *) continue ;; esac
    existing=$(findmnt -nro TARGET --source "$dev" | head -n1 || true)
    if [ -n "$existing" ]; then
      root="$existing"
    else
      mount -o ro "$dev" "$SRC_MNT" 2>/dev/null || continue
      root="$SRC_MNT"
    fi
    if found=$(search_tree "$root"); then
      if [ "$(disk_of "$dev")" = "$DISK" ]; then
        warn "found a config on $dev, but that is the disk about to be wiped; ignoring it"
        warn "copy it to another drive first if you need it"
      else
        FLAKE="$found"
        break
      fi
    fi
    umount "$SRC_MNT" 2>/dev/null || true
  done < <(lsblk -rpno NAME,FSTYPE | awk 'NF == 2')
fi
[ -n "$FLAKE" ] || die "no config found. Attach the drive with nixland/, or clone it and pass --flake DIR. Nothing was changed."
[ -f "$FLAKE/flake.nix" ] || die "no flake.nix in $FLAKE. Nothing was changed."
[ -d "$FLAKE/hosts/$HOST" ] || die "no hosts/$HOST in $FLAKE. Nothing was changed."
[ "$(disk_of_path "$FLAKE")" != "$DISK" ] || die "$FLAKE is on $DISK, which is about to be wiped. Copy it elsewhere first."
log "config: $FLAKE"

# Without .git, Nix sees every file, including the hardware config made below.
rm -rf "$WORK"
mkdir -p "$WORK"
rsync -rL --chmod=u+w --exclude=.git --exclude='_darcs*' --exclude='result*' "$FLAKE"/ "$WORK"/
umount "$SRC_MNT" 2>/dev/null || true

# ── 3. check network and config while the disk is still intact ──────────────
curl -fsS --max-time 15 -o /dev/null https://cache.nixos.org/nix-cache-info ||
  die "cannot reach cache.nixos.org. Connect with nmtui, then retry. Nothing was changed."
log "checking that the config defines '$HOST'"
nix --extra-experimental-features 'nix-command flakes' eval --raw \
  "path:$WORK#nixosConfigurations.$HOST.config.networking.hostName" >/dev/null ||
  die "the config does not evaluate. Nothing was changed."

# ── 4. last stop before data loss ───────────────────────────────────────────
echo
lsblk -po NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS "$DISK"
echo
if [ "$DRY" = 1 ]; then
  log "DRY RUN: would wipe $DISK, create ${PART}1 (1G EFI) and ${PART}2 (ext4 root),"
  log "DRY RUN: then run nixos-install for '$HOST' and set passwords. Nothing was changed."
  exit 0
fi
confirm "ERASE EVERYTHING on $DISK and install '$HOST'?" || die "cancelled. Nothing was changed."

# ── 5. partition, format, mount ─────────────────────────────────────────────
if mountpoint -q /mnt; then umount -R /mnt; fi
while read -r p; do
  swapoff "$p" 2>/dev/null || true
  while umount "$p" 2>/dev/null; do :; done
done < <(lsblk -rpno NAME "$DISK")

log "partitioning $DISK"
wipefs -af "$DISK" >/dev/null
sgdisk --zap-all "$DISK" >/dev/null
# 1G: two kernels per generation (default + eac) outgrow 512M.
sgdisk -n1:0:+1G -t1:ef00 -c1:BOOT -n2:0:0 -t2:8300 -c2:nixos "$DISK" >/dev/null
partprobe "$DISK" || true
udevadm settle
[ -b "${PART}1" ] && [ -b "${PART}2" ] || die "partitions did not appear on $DISK"

mkfs.fat -F 32 -n BOOT "${PART}1" >/dev/null
mkfs.ext4 -qF -L nixos "${PART}2"
udevadm settle
# By device, not by label: another disk may also have a "nixos" label.
mkdir -p /mnt
mount "${PART}2" /mnt
mkdir -p /mnt/boot
mount -o umask=0077 "${PART}1" /mnt/boot

# ── 6. hardware config ──────────────────────────────────────────────────────
log "generating hardware-configuration.nix"
nixos-generate-config --root /mnt
HW=/mnt/etc/nixos/hardware-configuration.nix
for part in "${PART}1" "${PART}2"; do
  uuid=$(blkid -s UUID -o value "$part")
  grep -q "$uuid" "$HW" || die "$HW does not mention $part ($uuid); stopping before install"
done
cp "$HW" "$WORK/hosts/$HOST/hardware-configuration.nix"

# ── 7. install ──────────────────────────────────────────────────────────────
log "installing (you will be asked for a root password at the end)"
nixos-install --root /mnt --flake "path:$WORK#$HOST"

# Keep the exact config that was installed, new hardware config included.
mkdir -p /mnt/etc/nixos/installed-flake
rsync -rl "$WORK"/ /mnt/etc/nixos/installed-flake/

# ── 8. verify ───────────────────────────────────────────────────────────────
problems=0
[ -f /mnt/boot/EFI/systemd/systemd-bootx64.efi ] || { warn "systemd-boot is missing from the EFI partition"; problems=1; }
[ -n "$(find /mnt/boot/loader/entries -name '*.conf' 2>/dev/null)" ] || { warn "no boot entries were written"; problems=1; }
[ -L /mnt/nix/var/nix/profiles/system ] || { warn "no system profile was created"; problems=1; }
[ "$problems" = 0 ] || die "the install finished but is not bootable; still mounted at /mnt"

if nixos-enter --root /mnt -c "id $LOGIN_USER" >/dev/null 2>&1; then
  log "set a password for $LOGIN_USER"
  until nixos-enter --root /mnt -c "passwd $LOGIN_USER"; do
    confirm "that failed; try again?" || { warn "$LOGIN_USER has no password; log in as root to set one"; break; }
  done
fi

log "done. The installed config is saved in /etc/nixos/installed-flake"
log "remove the stick and reboot"
