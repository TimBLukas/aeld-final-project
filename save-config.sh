#!/bin/bash
# Write the current buildroot/.config (e.g. after menuconfig) back to the
# project defconfig in base_external/configs/.
set -e
cd "$(dirname "$0")"
source shared.sh
make -C buildroot savedefconfig BR2_DEFCONFIG=${PROJECT_DEFCONFIG_REL_BUILDROOT}
echo "Saved to ${PROJECT_DEFCONFIG}"
