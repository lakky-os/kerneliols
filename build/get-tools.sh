#!/bin/bash
# Fetch userland build tools as debs and extract into kos-tools (no root needed)
set -e
BUILD=/home/z/my-project/kos-build
TOOLS=$BUILD/tools
DEBS=$BUILD/debs-tools
mkdir -p "$TOOLS" "$DEBS"
cd "$DEBS"

PKGS="debootstrap squashfs-tools xorriso grub-common grub-pc-bin grub-efi-amd64-bin mtools zstd fakeroot"

# resolve recursive deps
resolve() {
  apt-cache depends --recurse --no-recommends --no-suggests --no-conflicts \
    --no-breaks --no-replaces --no-enhances --no-pre-depends \
    --important "$@" 2>/dev/null | grep -E '^\w' | sort -u
}

DEPLIST=$(resolve $PKGS)
echo "Resolving $(echo "$DEPLIST" | wc -l) packages..."
apt-get download $DEPLIST 2>&1 | grep -Ev "^(Get|Ign)" | head -20 || true

echo "--- extracting ---"
for f in *.deb; do
  dpkg-deb -x "$f" "$TOOLS" 2>/dev/null || echo "skip $f"
done
echo "Extracted. deb count: $(ls *.deb | wc -l)"
ls "$TOOLS/usr/bin" | head -40
