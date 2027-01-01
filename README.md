# Final Project for AELD

Project Overview: [Link](https://github.com/TimBLukas/aeld-final-project/wiki/Project-Overview)

Project Schedule: [Link](https://github.com/users/TimBLukas/projects/3)

## Host requirements

Linux host with the [Buildroot build dependencies](https://buildroot.org/downloads/manual/manual.html#requirement). On Debian/Ubuntu:

```sh
sudo apt install build-essential git wget cpio unzip rsync bc file libncurses-dev
```

## Build

```sh
git clone --recursive https://github.com/TimBLukas/aeld-final-project.git
cd aeld-final-project
./build.sh
```

Output: `buildroot/output/images/sdcard.img`. `./clean.sh` removes the build output.

## Flash

```sh
sudo dd if=buildroot/output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress
```

Replace `/dev/sdX` with your SD card (check with `lsblk`).

## Serial console

`ttyAMA0`, 115200 baud, 8N1, 3.3 V. Connect GND to pin 6, the adapter's RX to pin 8 (TXD) and the adapter's TX to pin 10 (RXD).

```sh
picocom -b 115200 /dev/ttyUSB0
```

Log in as `root` (no password).

Without hardware: `./run-qemu.sh` (quit with Ctrl-A, then X).
