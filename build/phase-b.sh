#!/bin/bash
# Phase B: X11 desktop stack (Openbox + tint2 + jgmenu), Firefox, audio, network
set -e
source /home/z/my-project/kos-build/env.sh

export DEBIAN_FRONTEND=noninteractive
$BUILD/kchroot.sh '
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq 2>&1 | tail -1
echo "=== phase B install ==="
apt-get install -y -qq \
  lightdm lightdm-gtk-greeter \
  xserver-xorg xserver-xorg-core xserver-xorg-video-all xserver-xorg-input-all \
  x11-xserver-utils xdg-utils xdg-user-dirs shared-mime-info \
  openbox tint2 jgmenu dunst \
  firefox-esr firefox-esr-l10n-ru \
  pcmanfm lxterminal mousepad gpicview xarchiver gvfs gvfs-backends \
  network-manager network-manager-gnome \
  pipewire pipewire-pulse wireplumber pavucontrol alsa-utils \
  fonts-dejavu-core fonts-liberation fonts-noto-core \
  zenity libnotify-bin htop mc xterm \
  2>&1 | tail -8
echo "=== phase B done ==="
apt-get clean
rm -rf /var/lib/apt/lists/*
'
