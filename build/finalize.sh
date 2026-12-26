#!/bin/bash
# Финальная очистка чрута перед упаковкой в squashfs
set -e
source /home/z/my-project/kos-build/env.sh
CHROOT=$BUILD/chroot

# 1. удалить Xvfb (использовался для теста Calamares)
$BUILD/kchroot.sh '
export DEBIAN_FRONTEND=noninteractive
apt-get purge -y -qq xvfb x11-apps 2>/dev/null | tail -1 || true
apt-get autoremove -y -qq 2>&1 | tail -1 || true
apt-get clean
dpkg --configure -a 2>&1 | tail -1 || true
true'

# 2. восстановить обёрнутые бинарники
for f in systemd-tmpfiles systemd-hwdb udevadm; do
  for d in usr/bin usr/sbin bin sbin; do
    p="$CHROOT/$d/$f"
    if [ -f "$p.real" ]; then
      mv "$p.real" "$p"
      echo "restored: $d/$f"
    fi
  done
done

# 3. удалить policy-rc.d (в live-системе не нужен)
rm -f $CHROOT/usr/sbin/policy-rc.d

# 4. очистка временных файлов и журналов
rm -rf $CHROOT/tmp/* $CHROOT/tmp/.X* $CHROOT/tmp/.font-unix 2>/dev/null || true
rm -rf $CHROOT/var/tmp/*
rm -rf $CHROOT/var/log/*
rm -rf $CHROOT/run/*
rm -rf $CHROOT/var/cache/apt/archives/*
rm -rf $CHROOT/var/lib/apt/lists/*
rm -f  $CHROOT/root/.bash_history $CHROOT/root/.viminfo
rm -f  $CHROOT/etc/ssh/ssh_host* 2>/dev/null || true
rm -rf $CHROOT/var/backups/* 2>/dev/null || true
rm -rf $CHROOT/var/crash/* 2>/dev/null || true

# 5. machine-id: пустой (генерируется при первой загрузке)
rm -f $CHROOT/etc/machine-id && truncate -s0 $CHROOT/etc/machine-id
rm -f $CHROOT/var/lib/dbus/machine-id
ln -s /etc/machine-id $CHROOT/var/lib/dbus/machine-id

# 6. контрольные точки
echo "=== dpkg audit (должно быть пусто) ==="
$BUILD/kchroot.sh 'dpkg --audit | head -3; echo "audit-done"'
echo "=== ключевые файлы ==="
for f in etc/calamares/settings.conf etc/calamares/branding/kernelli/branding.desc \
         etc/calamares/qml/calamares/slideshow/Presentation.qml \
         usr/bin/kos-updater usr/bin/install-kernelli \
         etc/kernelli/version usr/share/backgrounds/kernelos-wallpaper.png \
         usr/share/calamares/helpers/kos-installer-cleanup \
         usr/share/calamares/helpers/calamares-bootloader-config \
         etc/lightdm/lightdm.conf.d/20-live-autologin.conf; do
  [ -e "$CHROOT/$f" ] && echo "OK   $f" || echo "MISS $f"
done
du -sh $CHROOT
df -h / | tail -1
