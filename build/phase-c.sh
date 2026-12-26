#!/bin/bash
# Phase C: Calamares installer + QML runtime + partitioning tools
set -e
source /home/z/my-project/kos-build/env.sh

export DEBIAN_FRONTEND=noninteractive
$BUILD/kchroot.sh '
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq 2>&1 | tail -1
echo "=== phase C install ==="
apt-get install -y -qq \
  calamares calamares-settings-debian \
  qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts \
  qml6-module-qtquick-window qml6-module-qtquick-templates qml6-module-qtquick-dialogs \
  qml6-module-qtqml qml6-module-qtqml-workerscript qml6-module-qtqml-models \
  qml6-module-qt-labs-folderlistmodel qml6-module-qt-labs-settings \
  python3 python3-yaml \
  parted os-prober dosfstools e2fsprogs exfatprogs ntfs-3g \
  cryptsetup efibootmgr efivar mtools \
  grub-common grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed \
  2>&1 | tail -6
echo "=== phase C done ==="
apt-get clean
rm -rf /var/lib/apt/lists/*
'
