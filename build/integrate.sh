#!/bin/bash
# Интеграция файлов Kernelli OS в чрут
set -e
source /home/z/my-project/kos-build/env.sh
K=/home/z/my-project/kernelli-os
CHROOT=$BUILD/chroot

# --- 1. фирменные файлы ОС (usr/, etc/) ---
cp -a $K/config/usr/.   $CHROOT/usr/
cp -a $K/config/etc/.   $CHROOT/etc/
chmod 755 $CHROOT/usr/bin/kos-updater $CHROOT/usr/bin/install-kernelli
chmod 644 $CHROOT/etc/sudoers.d/90-live-nopasswd
chmod 755 $CHROOT/usr/share/calamares/helpers/*.sh 2>/dev/null || true
chmod 755 $CHROOT/usr/share/calamares/helpers/calamares-bootloader-config \
          $CHROOT/usr/share/calamares/helpers/kos-installer-cleanup

# --- 2. конфигурация Calamares (полностью заменяет Debian) ---
rm -rf $CHROOT/etc/calamares/branding/debian $CHROOT/etc/calamares/branding/default
cp -a $K/config/calamares/. $CHROOT/etc/calamares/

# --- 2b. базовые QML Calamares: БЕЗ /etc/calamares/qml Calamares 3.3 не стартует ---
if [ ! -d $CHROOT/etc/calamares/qml ] && [ -d $CHROOT/usr/share/calamares/qml ]; then
  cp -a $CHROOT/usr/share/calamares/qml $CHROOT/etc/calamares/qml
  echo "qml dir created from /usr/share/calamares/qml"
fi

# --- 3. ассеты ---
mkdir -p $CHROOT/usr/share/backgrounds $CHROOT/usr/share/pixmaps
for s in 48 64 128; do mkdir -p $CHROOT/usr/share/icons/hicolor/${s}x${s}/apps; done
cp -a $K/assets/kernelos-wallpaper.png $CHROOT/usr/share/backgrounds/kernelos-wallpaper.png
cp -a $K/assets/logo-48.png  $CHROOT/usr/share/pixmaps/kernelos-logo.png
cp -a $K/assets/logo-64.png  $CHROOT/usr/share/pixmaps/kernelos-logo-64.png
cp -a $K/assets/kos-updater-48.png $CHROOT/usr/share/pixmaps/kos-updater.png
for s in 48 64 128; do
  cp -a $K/assets/kos-updater-$s.png $CHROOT/usr/share/icons/hicolor/${s}x${s}/apps/kos-updater.png
  cp -a $K/assets/logo-$s.png        $CHROOT/usr/share/icons/hicolor/${s}x${s}/apps/kernelli-os.png
done

# --- 4. иконка установщика на рабочий стол (skel) ---
mkdir -p $CHROOT/etc/skel/Desktop
cp -a $CHROOT/usr/share/applications/install-kernelli.desktop $CHROOT/etc/skel/Desktop/
chmod +x $CHROOT/etc/skel/Desktop/install-kernelli.desktop

# --- 5. статус-файлы ---
touch $CHROOT/etc/kernelli/.kos-integrated
echo "integrated: OK"
ls $CHROOT/etc/calamares/ && echo "calamares conf OK"
