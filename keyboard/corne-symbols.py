#!/usr/bin/env python3
"""Write the symbol layer (layer 2, hold the right thumb key) to the Vial Corne.

  python3 corne-symbols.py                 write the symbol layer
  python3 corne-symbols.py --restore FILE  write back a saved keymap JSON

Other layers are not touched unless restoring.
"""
import glob, json, os, select, struct, sys

LAYERS, ROWS, COLS, LAYER = 8, 4, 12, 2
T = 0x0001  # transparent: falls through to the base layer
sh = lambda k: 0x0200 | k
N = {str((i + 1) % 10): 0x1E + i for i in range(10)}
MINUS, EQUAL, LBRC, RBRC, BSLS, GRV = 0x2D, 0x2E, 0x2F, 0x30, 0x31, 0x35
F = [0x3A + i for i in range(12)]

# Matrix order. Column 6 is the extra inner key; row 3 is thumbs (0-8) and the
# outer right column (9-11).
SYMBOLS = [
    [GRV, *[sh(N[c]) for c in "12345"], T, *[sh(N[c]) for c in "67890"]],
    [T, MINUS, EQUAL, LBRC, RBRC, BSLS, T, sh(MINUS), sh(EQUAL), sh(LBRC), sh(RBRC), sh(BSLS)],
    [T, *F[0:5], T, *F[5:10]],
    [T, T, T, T, T, T, T, T, T, T, F[10], F[11]],
]


def find():
    for link in glob.glob("/dev/input/by-id/usb-Pilot_W-CORNE*hidraw"):
        dev = os.path.realpath(link)
        with open(f"/sys/class/hidraw/{os.path.basename(dev)}/device/report_descriptor", "rb") as f:
            if f.read(3) == b"\x06\x60\xff":
                return dev
    sys.exit("Corne not found; is it plugged in?")


fd = os.open(find(), os.O_RDWR)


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
    return [[list(flat[(l * ROWS + r) * COLS :][:COLS]) for r in range(ROWS)] for l in range(LAYERS)]


now = read_all()
if sys.argv[1:2] == ["--restore"]:
    with open(sys.argv[2]) as f:
        want = json.load(f)
else:
    want = [*now[:LAYER], SYMBOLS, *now[LAYER + 1 :]]

changed = 0
for l in range(LAYERS):
    for r in range(ROWS):
        for c in range(COLS):
            if now[l][r][c] != want[l][r][c]:
                query(0x05, l, r, c, *struct.pack(">H", want[l][r][c]))
                changed += 1
if read_all() != want:
    sys.exit("read-back does not match; run it again or use --restore")
print(f"{changed} keys changed; read-back matches")
