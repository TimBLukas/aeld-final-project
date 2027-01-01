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

## MPU-6050 wiring

The MPU-6050 accelerometer and gyroscope is connected to the Pi over I2C bus 1. A fifth wire carries the sensor's interrupt signal to GPIO4.

```mermaid
flowchart LR
  subgraph S[MPU-6050]
    VCC
    SDA
    SCL
    INT
    GND
  end
  subgraph P[Pi Zero W header]
    P1["Pin 1: 3.3 V"]
    P3["Pin 3: GPIO2 / SDA"]
    P5["Pin 5: GPIO3 / SCL"]
    P7["Pin 7: GPIO4"]
    P9["Pin 9: GND"]
  end
  VCC ---|"red, row 1"| P1
  SDA ---|"yellow, row 4"| P3
  SCL ---|"orange, row 3"| P5
  INT ---|"teal, row 8"| P7
  GND ---|"brown, row 2"| P9
```

| Sensor pin | Cable | Breadboard row | Pi pin | Pi signal | Purpose |
|---|---|---|---|---|---|
| VCC | Red | 1 | 1 | 3.3 V | Power |
| GND | Brown | 2 | 9 | GND | Ground |
| SCL | Orange | 3 | 5 | GPIO3 / SCL | I2C clock |
| SDA | Yellow | 4 | 3 | GPIO2 / SDA | I2C data |
| INT | Teal | 8 | 7 | GPIO4 | Interrupt |

XDA, XCL and AD0 (rows 5 to 7) are not connected. With AD0 open, the sensor board's pull-down resistor sets the I2C address to `0x68`.

### Assembly

1. Unplug the Pi's power and the serial adapter.
2. Plug the sensor into breadboard column e, with VCC in row 1 and INT in row 8.
3. Plug the male end of each cable into column a, in the row of its sensor pin.
4. Push the female ends onto the Pi header as listed above. Pin 1 is on the inner row, at the SD slot end.

### Notes

- Use 3.3 V only. Pins 2 and 4 carry 5 V, and the Pi's GPIOs are not 5 V tolerant.
- Sensor ground uses pin 9 because the serial adapter uses pin 6 for ground. The adapter also uses pins 8 (TXD) and 10 (RXD).
- The device tree overlay is configured in `base_external/board/rpi0w/config_0w.txt` (`dtparam=i2c_arm=on`, `dtoverlay=i2c-sensor,mpu6050,int_pin=4`).

### Check

```sh
cat /sys/bus/iio/devices/iio:device*/name   # expected: mpu6050
dmesg | grep -i -E "i2c|mpu|inv_"           # expected: no errors
grep mpu /proc/interrupts                   # expected: one inv_mpu entry
```

The messages `supply vdd not found, using dummy regulator` and `supply vddio not found, using dummy regulator` in `dmesg` are harmless.
