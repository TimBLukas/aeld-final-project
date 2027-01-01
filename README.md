# Final Project for AELD

Project Overview: [Link](https://github.com/TimBLukas/aeld-final-project/wiki/Project-Overview)

Project Schedule: [Link](https://github.com/users/TimBLukas/projects/3)

## Host requirements

Linux host with the [Buildroot build dependencies](https://buildroot.org/downloads/manual/manual.html#requirement). On Debian/Ubuntu:

```sh
sudo apt install build-essential git wget cpio unzip rsync bc file libncurses-dev
```

## Credentials

Wi-Fi and login secrets stay out of the repo. Put them in `secrets/secrets.env` (gitignored) before building:

```sh
cp secrets/secrets.env.example secrets/secrets.env
$EDITOR secrets/secrets.env
```

| Variable | Meaning |
|---|---|
| `WIFI_SSID`, `WIFI_PSK` | 2.4 GHz WPA2 network |
| `WIFI_COUNTRY` | Two-letter country code, e.g. `DE` |
| `SSH_PUBKEY_FILE` | Public key allowed to log in as `root` |
| `ROOT_PASSWORD` | Optional; empty means no password (serial login without one, SSH with the key only) |

Without the file the image still builds, but has no network access. After changing the file, run `./build.sh` again and reflash. The image then contains the secrets, so don't share `sdcard.img`.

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

Log in as `root` (no password unless `ROOT_PASSWORD` is set).

## SSH

The Pi joins the Wi-Fi at boot and gets its address via DHCP (hostname `gesture`). Find the IP with `ip addr show wlan0` on the serial console or in your router.

```sh
ssh root@<ip>
scp file.txt root@<ip>:/root/
scp root@<ip>:/root/file.txt .
```

Without hardware: `./run-qemu.sh` (quit with Ctrl-A, then X).
