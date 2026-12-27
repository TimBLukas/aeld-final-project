#!/bin/bash
# Configure Buildroot (first run only) and build the SD card image.
# Result: buildroot/output/images/sdcard.img
set -e
cd "$(dirname "$0")"
source shared.sh

git submodule update --init

# Secrets for post-build scripts (Wi-Fi, root password, SSH key).
# The file is gitignored; see secrets/secrets.env.example (Milestone 2).
if [ -f secrets/secrets.env ]; then
    set -a
    source secrets/secrets.env
    set +a
fi

if [ ! -e buildroot/.config ]; then
    echo "No buildroot/.config found, configuring..."
    if [ -e "${PROJECT_DEFCONFIG}" ]; then
        echo "Using ${PROJECT_DEFCONFIG}"
        make -C buildroot defconfig BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT} \
             BR2_DEFCONFIG=${PROJECT_DEFCONFIG_REL_BUILDROOT}
    else
        echo "Project defconfig missing, falling back to ${DEFAULT_DEFCONFIG}"
        make -C buildroot ${DEFAULT_DEFCONFIG} BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT}
    fi
fi

make -C buildroot BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT}
