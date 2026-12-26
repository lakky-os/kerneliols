#!/bin/bash
# Загрузочная диагностика ISO KernelOS 1.6.2 через serial console
# Ядро/initrd берутся из chroot (hardlink == содержимое ISO),
# squashfs live-boot находит НА ИЗОБРАЖЕНИИ 1.6.2.
source /home/z/my-project/kos-build/env.sh
export LD_LIBRARY_PATH=$LIB
CHROOT=$BUILD/chroot
ISO=/home/z/my-project/download/kerneliols-1.6.2.iso

{
  sleep 100
  echo "user"
  sleep 4
  echo "live"
  sleep 6
  echo 'echo ===MARK-LOGIN-OK==='
  sleep 2
  echo 'cat /etc/kernelli/version; head -2 /etc/os-release; uname -r'
  sleep 4
  echo 'echo ===VERSION-CHECK-DONE==='
  sleep 2
  echo 'systemctl is-active lightdm; mount | grep squashfs | head -2'
  sleep 5
  echo 'echo ===MARK-DONE===; poweroff -f 2>/dev/null'
  sleep 12
} | timeout 260 $TOOLS/usr/bin/qemu-system-x86_64 \
  -m 2048 -smp 2 -machine accel=tcg \
  -kernel $CHROOT/boot/vmlinuz-6.12.122+deb13-amd64 \
  -initrd $CHROOT/boot/initrd.img-6.12.122+deb13-amd64 \
  -append "boot=live components systemd.unit=multi-user.target console=ttyS0,115200" \
  -cdrom $ISO \
  -display none -serial stdio -monitor none \
  -L $TOOLS/usr/share/seabios -L $TOOLS/usr/share/qemu \
  2>/dev/null | grep -vE "^\[|^\.$|random:" | tail -50
