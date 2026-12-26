#!/bin/bash
# kchroot: run command inside Kernelli OS build chroot via proot (no root needed)
# usage: kchroot.sh "<command>"
BUILD=/home/z/my-project/kos-build
CHROOT=$BUILD/chroot
exec env -u LD_LIBRARY_PATH -u GRUB_PREFIX_DIR -u DEBOOTSTRAP_DIR \
  $BUILD/proot -0 -r $CHROOT -b /dev -b /proc -b /sys -b /dev/pts -w / \
  /bin/sh -c "$1"
