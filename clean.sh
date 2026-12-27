#!/bin/bash
# Remove all build output and buildroot/.config (downloads in dl/ are kept).
# The next ./build.sh reconfigures from the project defconfig.
set -e
cd "$(dirname "$0")"
make -C buildroot distclean
