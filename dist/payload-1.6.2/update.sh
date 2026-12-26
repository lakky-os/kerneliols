#!/bin/bash
# post-apply: старая версия = $1
set -e
update-desktop-database /usr/share/applications 2>/dev/null || true
jgmenu_run pmenu 2>/dev/null || true
echo "$(date '+%F %T') KernelOS обновлён: $1 -> $(cat /etc/kernelli/version 2>/dev/null)" \
  >> /var/log/kernelli-updates.log
exit 0
