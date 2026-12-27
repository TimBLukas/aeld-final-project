#!/bin/bash
# Variables shared by build.sh and save-config.sh.
# Paths ending in _REL_BUILDROOT are relative to buildroot/, because
# make is always invoked with -C buildroot.

EXTERNAL_REL_BUILDROOT=../base_external

# Project defconfig (relative to the repo root and to buildroot/)
PROJECT_DEFCONFIG=base_external/configs/gesture_rpi0w_defconfig
PROJECT_DEFCONFIG_REL_BUILDROOT=../${PROJECT_DEFCONFIG}

# Stock Buildroot defconfig, used only if the project defconfig is missing
DEFAULT_DEFCONFIG=raspberrypi0w_defconfig
