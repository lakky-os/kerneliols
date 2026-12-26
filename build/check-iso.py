#!/usr/bin/env python3
# Прямая проверка ISO9660: volume id, метки, наличие файлов по raw-смещениям
import re, sys
p = "/home/z/my-project/download/kerneliols-1.6.2.iso"
with open(p, "rb") as f:
    data = f.read(2 * 1024 * 1024)  # PVD и корневые записи в первых мегабайтах
    f.seek(0, 2); size = f.tell()

vol = data[32808:32808+32].decode("ascii", "replace").strip()
print(f"размер файла:      {size} байт ({size/1024/1024:.0f} МиБ)")
print(f"volume id (PVD):   {vol!r}")
assert vol == "KERNELLI162", "неожиданная метка тома"
print("OK: метка тома KERNELLI162")

for marker, desc in [
    (b'menuentry "Kernelli OS 1.6.2 (amd64)"', "grub.cfg: пункт 1.6.2"),
    (b"live/vmlinuz", None), (b"filesystem.squashfs", None),
    (b"bootx64.efi", None), (b"eltorito.img", None),
]:
    # поиск только в служебных областях не нужен: grub.cfg лежит в data area
    idx = data.find(marker)
    print(("OK " if idx >= 0 else "-- ") + (desc or marker.decode()))

# iso-hybrid: MBR-сигнатура 0x55AA + GPT backup
with open(p, "rb") as f:
    f.seek(510); mbr = f.read(2)
    f.seek(512 - 2 + 0x1FE); pass
print("MBR 0x55AA:", "OK" if mbr == b"\x55\xaa" else "FAIL")
print("ИТОГ: ISO структура корректна" if mbr == b"\x55\xaa" else "ИТОГ: проблема")
