#!/bin/bash
# Сборка ISO Kernelli OS (xorriso + grub BIOS/UEFI, проверенный рецепт)
# Использование: VERSION=1.6.2 build-iso2.sh
set -e
source /home/z/my-project/kos-build/env.sh
VERSION="${VERSION:-1.6.2}"
VORTAG="KERNELLI$(echo "$VERSION" | tr -d .)"   # метка тома ISO9660 (KERNELLI162)
GP=$TOOLS/usr/lib/grub
CHROOT=$BUILD/chroot
ISO_TREE=$BUILD/iso-tree
EFI_TREE=$BUILD/efi-tree
OUT=/home/z/my-project/download/kerneliols-$VERSION.iso

echo "=== Версия $VERSION, метка тома $VORTAG ==="

rm -rf $ISO_TREE
mkdir -p $ISO_TREE/live $ISO_TREE/boot/grub/i386-pc $ISO_TREE/boot/grub/x86_64-efi

echo "=== 1. ядро + initrd + squashfs ==="
# жёсткие ссылки вместо копий — экономия ~1 ГБ при сборке
ln -f $CHROOT/boot/vmlinuz-* $ISO_TREE/live/vmlinuz
ln -f $CHROOT/boot/initrd.img-* $ISO_TREE/live/initrd.img
ln -f $BUILD/filesystem.squashfs $ISO_TREE/live/filesystem.squashfs

echo "=== 2. grub.cfg ==="
cat > $ISO_TREE/boot/grub/grub.cfg <<EOF
set timeout=15
set default=0

menuentry "Kernelli OS $VERSION (amd64)" {
    linux /live/vmlinuz boot=live components quiet locales=ru_RU.UTF-8
    initrd /live/initrd.img
}

menuentry "Kernelli OS $VERSION — безопасный режим (nomodeset)" {
    linux /live/vmlinuz boot=live components quiet nomodeset locales=ru_RU.UTF-8
    initrd /live/initrd.img
}

menuentry "Kernelli OS $VERSION — загрузка в ОЗУ (toram)" {
    linux /live/vmlinuz boot=live toram components quiet locales=ru_RU.UTF-8
    initrd /live/initrd.img
}

menuentry "Перезагрузка" {
    reboot
}

menuentry "Выключение" {
    halt
}
EOF

echo "=== 3. модули GRUB на ISO ==="
cp $GP/i386-pc/*.mod $ISO_TREE/boot/grub/i386-pc/
cp $GP/x86_64-efi/*.mod $ISO_TREE/boot/grub/x86_64-efi/

echo "=== 4. ранний конфиг + core.img (BIOS) ==="
cat > /tmp/grub-early.cfg <<EOF
search.fs_label $VORTAG root
set prefix=(\$root)/boot/grub
EOF
$TOOLS/usr/bin/grub-mkimage -O i386-pc -d $GP/i386-pc \
  -o /tmp/grub-core-bios.img \
  -c /tmp/grub-early.cfg \
  -p '(cd)/boot/grub' \
  biosdisk iso9660 gzio search_label normal configfile linux echo test sleep all_video
# ВАЖНО: eltorito.img = cdboot.img + core.img (без boot.img!)
cat $GP/i386-pc/cdboot.img /tmp/grub-core-bios.img > $ISO_TREE/boot/grub/i386-pc/eltorito.img

echo "=== 5. EFI bootx64.efi ==="
rm -rf $EFI_TREE && mkdir -p $EFI_TREE/EFI/BOOT
$TOOLS/usr/bin/grub-mkimage -O x86_64-efi -d $GP/x86_64-efi \
  -o $EFI_TREE/EFI/BOOT/bootx64.efi \
  -c /tmp/grub-early.cfg \
  -p '/boot/grub' \
  iso9660 search_label normal configfile linux gzio echo test sleep all_video font gfxterm
rm -f $ISO_TREE/boot/grub/efi.img
mformat -C -i $ISO_TREE/boot/grub/efi.img -T 4096 -h 16 -s 32 ::
mmd    -i $ISO_TREE/boot/grub/efi.img ::/EFI
mmd    -i $ISO_TREE/boot/grub/efi.img ::/EFI/BOOT
mcopy  -i $ISO_TREE/boot/grub/efi.img $EFI_TREE/EFI/BOOT/bootx64.efi ::/EFI/BOOT/bootx64.efi

echo "=== 6. xorriso ==="
rm -f $OUT $OUT.sha256
cd $BUILD
$TOOLS/usr/bin/xorriso -as mkisofs \
  -r \
  -V "$VORTAG" \
  -o $OUT \
  -isohybrid-mbr $GP/i386-pc/boot_hybrid.img \
  -b boot/grub/i386-pc/eltorito.img \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot \
  -e boot/grub/efi.img -no-emul-boot \
  -isohybrid-gpt-basdat \
  $ISO_TREE 2>&1 | tail -3

echo "=== 7. готово ==="
$TOOLS/usr/bin/xorriso -indev $OUT -report_el_torito plain 2>&1 | grep "El Torito boot img" | head -3
rm -rf $ISO_TREE
ls -la $OUT
sha256sum $OUT > $OUT.sha256
cat $OUT.sha256
df -h / | tail -1
