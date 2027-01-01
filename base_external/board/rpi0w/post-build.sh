#!/bin/sh
# Put the secrets from secrets/secrets.env into the target rootfs:
# Wi-Fi credentials, SSH public key and (optionally) the root password.
# Without secrets.env the image still builds, just without network login.
set -eu
TARGET_DIR=$1
REPO_DIR=$(cd "$(dirname "$0")/../../.." && pwd)
SECRETS=$REPO_DIR/secrets/secrets.env

WIFI_SSID= WIFI_PSK= WIFI_COUNTRY=DE SSH_PUBKEY_FILE= ROOT_PASSWORD=
if [ -f "$SECRETS" ]; then
    . "$SECRETS"
else
    echo "WARNING: $SECRETS not found, building without Wi-Fi and SSH access"
fi

# Wi-Fi
WPA_CONF=$TARGET_DIR/etc/wpa_supplicant.conf
if [ -n "$WIFI_SSID" ] && [ -n "$WIFI_PSK" ]; then
    umask 077
    cat > "$WPA_CONF" <<WPA
ctrl_interface=/var/run/wpa_supplicant
country=$WIFI_COUNTRY

network={
    ssid="$WIFI_SSID"
    psk="$WIFI_PSK"
}
WPA
    umask 022
else
    echo "WARNING: WIFI_SSID or WIFI_PSK not set, no Wi-Fi"
    rm -f "$WPA_CONF"
fi

# SSH key for root
KEYS=$TARGET_DIR/root/.ssh/authorized_keys
if [ -n "$SSH_PUBKEY_FILE" ]; then
    install -d -m 700 "$TARGET_DIR/root/.ssh"
    install -m 600 "$SSH_PUBKEY_FILE" "$KEYS"
else
    echo "WARNING: SSH_PUBKEY_FILE not set, no SSH key login"
    rm -f "$KEYS"
fi

# Root password (Buildroot resets it to empty on every build)
if [ -n "$ROOT_PASSWORD" ]; then
    HASH=$("$HOST_DIR/bin/mkpasswd" -m sha-512 "$ROOT_PASSWORD")
    sed -i "s|^root:[^:]*:|root:$HASH:|" "$TARGET_DIR/etc/shadow"
fi
