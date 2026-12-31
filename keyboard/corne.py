#!/usr/bin/env python3
"""Save or load the Vial Corne's keymap and key overrides.

  python3 corne.py save FILE     keyboard -> file
  python3 corne.py load FILE     file -> keyboard, then read back and compare

corne.json is the current layout:
  0 base     1 active while Shift is held (tap = Caps Lock, hold = Super)
  2 symbols  3 numbers, arrows, tabs, media
Layer 1 has to stay below 2 and 3, so Ctrl on layer 3 still wins over it.
"""
import glob, json, os, select, struct, sys

LAYERS, ROWS, COLS, OVERRIDES = 8, 4, 12, 32


def find():
    for link in glob.glob("/dev/input/by-id/usb-Pilot_W-CORNE*hidraw"):
        dev = os.path.realpath(link)
        with open(f"/sys/class/hidraw/{os.path.basename(dev)}/device/report_descriptor", "rb") as f:
            if f.read(3) == b"\x06\x60\xff":
                return dev
    sys.exit("Corne not found; is it plugged in?")


def query(*data):
    os.write(fd, b"\0" + bytes(data).ljust(32, b"\0"))
    if not select.select([fd], [], [], 3)[0]:
        sys.exit("the keyboard did not answer")
    return os.read(fd, 32)


def read_all():
    total, buf = LAYERS * ROWS * COLS * 2, b""
    while len(buf) < total:
        size = min(28, total - len(buf))
        buf += query(0x12, *struct.pack(">HB", len(buf), size))[4 : 4 + size]
    flat = struct.unpack(f">{total // 2}H", buf)
    keymap = [[list(flat[(l * ROWS + r) * COLS :][:COLS]) for r in range(ROWS)] for l in range(LAYERS)]
    return {"keymap": keymap, "key_overrides": [query(0xFE, 0x0D, 5, i)[1:11].hex() for i in range(OVERRIDES)]}


if len(sys.argv) != 3 or sys.argv[1] not in ("save", "load"):
    sys.exit(__doc__)
fd = os.open(find(), os.O_RDWR)
now = read_all()
if sys.argv[1] == "save":
    with open(sys.argv[2], "w") as f:
        json.dump(now, f)
    sys.exit()

with open(sys.argv[2]) as f:
    want = json.load(f)
changed = 0
for l in range(LAYERS):
    for r in range(ROWS):
        for c in range(COLS):
            if now["keymap"][l][r][c] != want["keymap"][l][r][c]:
                query(0x05, l, r, c, *struct.pack(">H", want["keymap"][l][r][c]))
                changed += 1
for i, (a, b) in enumerate(zip(now["key_overrides"], want["key_overrides"])):
    if a != b:
        query(0xFE, 0x0D, 6, i, *bytes.fromhex(b))
        changed += 1
if read_all() != want:
    sys.exit("read-back does not match; run it again, or load a backup")
print(f"{changed} settings changed; read-back matches")
