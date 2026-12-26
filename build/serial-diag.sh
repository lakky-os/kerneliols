#!/bin/bash
# Диагностика live-сессии через последовательную консоль (pipe-fed stdio)
source /home/z/my-project/kos-build/env.sh
export LD_LIBRARY_PATH=$LIB
CHROOT=$BUILD/chroot

{
  sleep 100
  echo "user"
  sleep 4
  echo "live"
  sleep 6
  echo 'echo ===MARK-LOGIN-OK==='
  sleep 2
  echo 'systemctl is-active lightdm; systemctl status lightdm --no-pager 2>&1 | head -12'
  sleep 5
  echo 'ls -la /var/log/lightdm/ 2>/dev/null; cat /var/log/lightdm/lightdm.log 2>/dev/null | tail -25'
  sleep 5
  echo 'cat /var/log/Xorg.0.log 2>/dev/null | grep -E "(EE|Fatal)" | head -8; ps aux | grep -E "Xorg|openbox|tint2|pcmanfm|lightdm" | grep -v grep | head -12'
  sleep 6
  echo 'echo ===MARK-DONE===; poweroff -f 2>/dev/null'
  sleep 12
} | timeout 220 $TOOLS/usr/bin/qemu-system-x86_64 \
  -m 2048 -smp 2 -machine accel=tcg \
  -kernel $CHROOT/boot/vmlinuz-6.12.122+deb13-amd64 \
  -initrd $CHROOT/boot/initrd.img-6.12.122+deb13-amd64 \
  -append "boot=live components systemd.unit=multi-user.target console=ttyS0,115200" \
  -cdrom /home/z/my-project/download/kerneliols-1.6.0.iso \
  -display none -serial stdio -monitor none \
  -L $TOOLS/usr/share/seabios -L $TOOLS/usr/share/qemu \
  2>/dev/null | grep -vE "^\[|^\.$|random:" | tail -70
