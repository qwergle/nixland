#!/usr/bin/env bash
# Write the installer ISO to a USB stick, erasing the stick.
#   sudo ./installer/flash.sh /dev/sdX [path/to.iso]
set -euo pipefail
die() { echo "xx  $*" >&2; exit 1; }

TARGET="${1:-}"
ISO="${2:-$(dirname "$(readlink -f "$0")")/../result}"
[ -n "$TARGET" ] || die "usage: sudo $0 /dev/sdX [path/to.iso]"
[ "$(id -u)" = 0 ] || die "run with sudo"

if [ -d "$ISO" ]; then
  shopt -s nullglob
  isos=("$ISO"/iso/*.iso)
  [ "${#isos[@]}" = 1 ] || die "expected one ISO in $ISO/iso"
  ISO="${isos[0]}"
fi
[ -s "$ISO" ] || die "no ISO at $ISO; build it with: nix build ./installer"

TARGET=$(readlink -f "$TARGET")
[ -b "$TARGET" ] || die "$TARGET is not a block device"
[ "$(lsblk -dno TYPE "$TARGET")" = disk ] || die "$TARGET is not a whole disk"
[ "$(lsblk -dno TRAN "$TARGET")" = usb ] || die "$TARGET is not a USB drive"
size=$(stat -Lc %s "$ISO")
[ "$(blockdev --getsize64 "$TARGET")" -ge "$size" ] || die "the ISO does not fit on $TARGET"

echo "ISO:    $ISO"
lsblk -po NAME,SIZE,MODEL,LABEL,MOUNTPOINTS "$TARGET"
read -r -p "ERASE EVERYTHING on $TARGET? Type YES: " ans
[ "$ans" = YES ] || die "cancelled; nothing was changed"

while read -r p; do
  while umount "$p" 2>/dev/null; do :; done
done < <(lsblk -rpno NAME "$TARGET")
[ -z "$(lsblk -rno MOUNTPOINTS "$TARGET" | tr -d '[:space:]')" ] || die "$TARGET is still in use; close anything using it"

wipefs -af "$TARGET" >/dev/null
dd if="$ISO" of="$TARGET" bs=4M status=progress conv=fsync
echo "verifying"
blockdev --flushbufs "$TARGET"
cmp -n "$size" "$ISO" "$TARGET" || die "the stick does not match the ISO; try again or use another stick"
echo "done: $TARGET matches the ISO"
