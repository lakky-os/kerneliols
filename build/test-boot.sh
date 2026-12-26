#!/bin/bash
# Тест загрузки Kernelli OS 1.6.0 ISO в qemu (TCG, без KVM)
source /home/z/my-project/kos-build/env.sh
export LD_LIBRARY_PATH=$LIB

ISO=/home/z/my-project/download/kerneliols-1.6.0.iso
LOG=/home/z/my-project/kos-build/qemu-boot.log

# без графики: консоль на serial, чтобы видеть журнал загрузки
timeout 420 $TOOLS/usr/bin/qemu-system-x86_64 \
  -m 2048 -smp 2 \
  -machine accel=tcg \
  -cdrom $ISO \
  -boot d \
  -display none \
  -serial file:$LOG \
  -no-reboot \
  -monitor none \
  -append "" \
  > /dev/null 2>&1
RC=$?
echo "qemu RC=$RC"
echo "=== последние строки загрузочного журнала ==="
tail -30 $LOG
