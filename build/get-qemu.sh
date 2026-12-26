#!/bin/bash
# Достать qemu-system-x86_64 в userland (для теста загрузки ISO)
set -e
source /home/z/my-project/kos-build/env.sh
DEBS=$BUILD/debs-qemu
mkdir -p $DEBS
cd $DEBS

PKGS="qemu-system-x86"

resolve() {
  apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts \
    --no-breaks --no-replaces --no-enhances --no-pre-depends \
    --important "$@" 2>/dev/null | grep -E '^\w' | sort -u
}

DEPLIST=$(resolve $PKGS)
echo "Resolving $(echo "$DEPLIST" | wc -l) packages..."
apt-get download $DEPLIST 2>&1 | grep -Ev "^(Get|Ign)" | head -5 || true

for f in *.deb; do
  dpkg-deb -x "$f" "$TOOLS" 2>/dev/null || echo "skip $f"
done
echo "deb count: $(ls *.deb | wc -l)"
ls $TOOLS/usr/bin/qemu-system-x86_64 && echo "qemu extracted"
