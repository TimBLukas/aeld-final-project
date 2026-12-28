#!/bin/bash

# Boot the Buildroot image in QEMU (raspi0 = Pi Zero / BCM2835)
# 
# Usage:
#   ./run-qemu.sh           # boot; reuse the QEMU copy of the SD image if it is up to date
#   ./run-qemu.sh --fresh   # boot with a fresh copy of sdcard.img (discard changes made in QEMU)
# 
# Quit QEMU with Ctrl-A, then X.
#
# Not emulated: Wi-Fi, Bluetooth, GPU firmware (config.txt/cmdline.txt are ignored),
# I2C sensors. Use the real board for these.

set -e
cd "$(dirname "$0")"

IMAGES=buildroot/output/images
WORK=${IMAGES}/qemu
SDCARD=${IMAGES}/sdcard.img
KERNEL=${IMAGES}/zImage
DTB=${IMAGES}/bcm2708-rpi-zero-w.dtb

QEMU_SD=${WORK}/sdcard.img
QEMU_DTB=${WORK}/zero-w-miniuart.dtb
CMDLINE="root=/dev/mmcblk0p2 rootwait console=ttyAMA0,115200"

# --- Checks --------
for tool in qemu-system-arm qemu-img fdtget fdtput; do
    if ! command -v "$tool" >/dev/null; then
        echo "Missing tool: $tool"
        echo "Install with: sudo apt install qemu-system-arm qemu-utils device-tree-compiler"
        exit 1
    fi
done

for f in "$SDCARD" "$KERNEL" "$DTB"; do
    if [ ! -e "$f" ]; then
        echo "Missing $f - run ./build.sh first"
        exit 1
    fi
done

mkdir -p "$WORK"


# --- SD card copy --------
# QEMU needs an SD card whose size is a power of 2, and works on a copy so
# the original sdcard.img stays untouched for flashing.
if [ "$1" = "--fresh" ] || [ ! -e "$QEMU_SD" ] || [ "$SDCARD" -nt "$QEMU_SD" ]; then
    echo "Copying $SDCARD -> $QEMU_SD"
    cp "$SDCARD" "$QEMU_SD"

    size=$(stat -c %s "$QEMU_SD")
    target=1
    while [ "$target" -lt "$size" ]; do
        target=$((target * 2))
    done
    if [ "$target" -ne "$size" ]; then
        echo "Resizing SD copy to $((target / 1024 / 1024)) MiB (power of 2)"
        qemu-img resize -q -f raw "$QEMU_SD" "$target"
    fi
fi


# --- Device tree --------
# QEMU gets a patched copy of the dtb (the one in sdcard.img is untouched).
# It is cheap to generate, so rebuild it on every run.
echo "Preparing device tree for QEMU"
cp "$DTB" "$QEMU_DTB"

# 1. Serial console: on real hardware the Pi firmware applies
#    dtoverlay=miniuart-bt from config.txt. QEMU skips the firmware, and
#    fdtoverlay cannot apply the precompiled overlay to this dtb
#    (FDT_ERR_NOTFOUND). Do the same by hand: detach Bluetooth from the PL011
#    and swap the serial aliases, otherwise the PL011 is ttyAMA1, not ttyAMA0.
PL011=/soc/serial@7e201000
MINIUART=/soc/serial@7e215040
if fdtget -l "$QEMU_DTB" "$PL011" | grep -qx bluetooth; then
    fdtput -r "$QEMU_DTB" "$PL011/bluetooth"
fi
fdtput -t s "$QEMU_DTB" /aliases serial0 "$PL011"
fdtput -t s "$QEMU_DTB" /aliases serial1 "$MINIUART"

# 2. Power domains: QEMU (seen with 6.2) does not emulate the "asb" registers,
#    so bcm2835_power_probe crashes and the SD card never shows up. Without
#    the "asb" region the kernel skips that driver; keep only the "pm" region.
PM=/soc/watchdog@7e100000
fdtput -t x "$QEMU_DTB" "$PM" reg 7e100000 114
fdtput -t s "$QEMU_DTB" "$PM" reg-names pm


# --- Boot --------
echo "Booting in QEMU (quit: Ctrl-A, then X)"
exec qemu-system-arm \
    -M raspi0 -m 512 \
    -kernel "$KERNEL" \
    -dtb "$QEMU_DTB" \
    -drive file="$QEMU_SD",if=sd,format=raw \
    -append "$CMDLINE" \
    -serial mon:stdio \
    -nographic

# EOF
