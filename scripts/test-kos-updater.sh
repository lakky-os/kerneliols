#!/bin/bash
# Функциональный тест kos-updater 1.6.2 на хосте (без GUI):
# поднимаем локальный HTTP-сервер как «GitHub», проверяем --check, ver_cmp, apply-защиту.
set -u
U=/home/z/my-project/kernelli-os/config/usr/bin/kos-updater
T=/tmp/kostest
rm -rf $T && mkdir -p $T/cache $T/stamp

bash -n $U && echo "OK: bash -n" || exit 1

# 1. ver_cmp
v() { KOS_VERSION_FILE=$T/v1 bash -c "
CONF=/dev/null VER_FILE=$T/v1 CACHE_DIR=$T/cache LOG_FILE=$T/log STAMP_DIR=$T/stamp
source /dev/stdin <<'EOF2'
$(sed -n '/^is_root()/,/^run_root() {/p' $U | head -0; cat $U | sed '1,/^case "\${1:-}" in$/d')
EOF2
"; }
# проще: отдельные вызовы через --version-info
echo -n "1.6.0" > $T/v1
echo -n "1.6.2" > $T/v2

# 2. манифест и «сервер»
SHA=deadbeef0000000000000000000000000000000000000000000000000000dead
cat > $T/manifest.json <<EOF
{"channel":"stable","version":"1.6.2","date":"2026-12-27","notes":"Тестовая заметка","min_version":"1.6.0","url":"http://127.0.0.1:8099/kerneliols-update-1.6.2.tar.zst","sha256":"$SHA"}
EOF
cat > $T/conf <<EOF
MANIFEST_URL="http://127.0.0.1:8099/manifest.json"
EOF
(cd $T && python3 -m http.server 8099 --bind 127.0.0.1 >/dev/null 2>&1 & echo $! > $T/srv.pid)
sleep 1

# 3. --check: 1.6.0 → 1.6.2 должно сработать
rm -rf $T/stamp
KOS_UPDATER_CONF=$T/conf KOS_VERSION_FILE=$T/v1 KOS_CACHE_DIR=$T/cache \
  KOS_LOG_FILE=$T/log KOS_STAMP_DIR=$T/stamp $U --check
RC=$?
[ -s $T/stamp/last-manifest.json ] && echo "OK: --check нашёл 1.6.2 (rc=$RC, manifest сохранён)" || echo "FAIL: --check"

# 4. --check: система уже 1.6.2 → обновления нет, stamp не пишется
rm -rf $T/stamp
KOS_UPDATER_CONF=$T/conf KOS_VERSION_FILE=$T/v2 KOS_CACHE_DIR=$T/cache \
  KOS_LOG_FILE=$T/log KOS_STAMP_DIR=$T/stamp $U --check
[ -e $T/stamp/last-manifest.json ] && echo "FAIL: лишнее уведомление при равных версиях" || echo "OK: при 1.6.2 уведомления нет"

# 5. min_version: 1.5.0 < min 1.6.0 → блокировка
echo -n "1.5.0" > $T/v0
rm -rf $T/stamp
KOS_UPDATER_CONF=$T/conf KOS_VERSION_FILE=$T/v0 KOS_CACHE_DIR=$T/cache \
  KOS_LOG_FILE=$T/log KOS_STAMP_DIR=$T/stamp $U --check
[ -e $T/stamp/last-manifest.json ] && echo "FAIL: min_version не сработал" || echo "OK: min_version блокирует 1.5.0"

# 6. --apply: неверный файл и неверный SHA (без root, до run_root)
KOS_VERSION_FILE=$T/v1 $U --apply /nonexistent.pkg "" | rg -q NOFILE && echo "OK: apply NOFILE"
echo "test" > $T/fake.zst
KOS_VERSION_FILE=$T/v1 $U --apply $T/fake.zst "$SHA" | rg -q SHAFAIL && echo "OK: apply SHAFAIL"

# 7. текущая версия из --version-info
KOS_VERSION_FILE=$T/v1 $U --version-info | rg -q "1.6.0" && echo "OK: --version-info"

kill $(cat $T/srv.pid) 2>/dev/null
echo "=== журнал ==="; cat $T/log 2>/dev/null | tail -3
