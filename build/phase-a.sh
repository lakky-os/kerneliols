#!/bin/bash
# Phase A: apt config, locales, firmware, kernel, live system
set -e
source /home/z/my-project/kos-build/env.sh
CHROOT=$BUILD/chroot

mkdir -p $CHROOT/etc/apt/sources.list.d
cat > $CHROOT/etc/apt/sources.list <<'EOF'
deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware
deb http://deb.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
EOF

export DEBIAN_FRONTEND=noninteractive

$BUILD/kchroot.sh '
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
echo "=== phase A install ==="
apt-get install -y -qq --no-install-recommends \
  systemd systemd-sysv dbus dbus-user-session dbus-x11 \
  locales keyboard-configuration console-setup console-setup-linux \
  sudo polkitd pkexec lxpolkit \
  linux-image-amd64 live-boot live-config live-config-systemd \
  firmware-linux-free firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 \
  pciutils usbutils psmisc file less nano \
  2>&1 | tail -12
echo "=== phase A done ==="
apt-get clean
rm -rf /var/lib/apt/lists/*
df -h / 2>/dev/null | tail -1
'
