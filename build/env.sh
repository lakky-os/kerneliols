#!/bin/bash
# Environment for rootless Kernelli OS build
export BUILD=/home/z/my-project/kos-build
export TOOLS=$BUILD/tools
export LIB=$TOOLS/usr/lib/x86_64-linux-gnu:$TOOLS/lib/x86_64-linux-gnu
export PATH=$TOOLS/usr/bin:$TOOLS/usr/sbin:$PATH
export DEBOOTSTRAP_DIR=$TOOLS/usr/share/debootstrap
export LD_LIBRARY_PATH=$LIB
export GRUB_PREFIX_DIR=$TOOLS/usr/lib/grub
export PROOT=$BUILD/proot
export CHROOT=$BUILD/chroot
alias proot="$PROOT -R $CHROOT"
