#!/bin/bash
# Мини-тест: GRUB core с выводом на serial (быстрая итерация)
set -e
source /home/z/my-project/kos-build/env.sh
GP=$TOOLS/usr/lib/grub
T=$BUILD/grubtest
rm -rf $T && mkdir -p $T/boot/grub/i386-pc

# модули на ISO
cp $GP/i386-pc/*.mod $T/boot/grub/i386-pc/

# ранний конфиг: serial виден сразу, затем поиск по метке
cat > /tmp/gt-early.cfg <<'EOF'
serial --unit=0 --speed=115200
terminal_input serial console
terminal_output serial console
echo "=== grub early cfg running ==="
search.fs_label GRUBTEST root
set prefix=($root)/boot/grub
echo "prefix=$prefix"
EOF

# grub.cfg на ISO
cat > $T/boot/grub/grub.cfg <<'EOF'
echo "=== grub.cfg loaded OK ==="
ls /boot/grub/
insmod linux
echo "=== linux module loaded ==="
EOF

# core.img
$TOOLS/usr/bin/grub-mkimage -O i386-pc -d $GP/i386-pc \
  -o /tmp/gt-core.img \
  -c /tmp/gt-early.cfg \
  -p '(cd)/boot/grub' \
  biosdisk iso9660 gzio serial search_label normal configfile linux echo test sleep
cat $GP/i386-pc/cdboot.img /tmp/gt-core.img > $T/boot/grub/i386-pc/eltorito.img

# маленький ISO
$TOOLS/usr/bin/xorriso -as mkisofs -r -V "GRUBTEST" -o /tmp/grubtest.iso \
  -b boot/grub/i386-pc/eltorito.img -no-emul-boot -boot-load-size 4 -boot-info-table \
  $T 2>&1 | tail -1

# загрузка в qemu, serial в файл
export LD_LIBRARY_PATH=$LIB
rm -f /tmp/gt-serial.log
timeout 40 $TOOLS/usr/bin/qemu-system-x86_64 -m 512 -machine accel=tcg \
  -cdrom /tmp/grubtest.iso -boot d -display none \
  -serial file:/tmp/gt-serial.log -monitor none \
  -L $TOOLS/usr/share/seabios -L $TOOLS/usr/share/qemu > /dev/null 2>&1 || true
echo "=== serial output ==="
cat /tmp/gt-serial.log
