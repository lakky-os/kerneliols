# Обновления Kernelli OS через GitHub

## Как это работает (для пользователя)

В Kernelli OS 1.6.0 в меню **Настройки** появился пункт **«Обновление KernelOS»**
(`kos-updater`). Он позволяет обновлять систему **без скачивания ISO-образа**:

1. Проверяет манифест обновлений на GitHub (raw.githubusercontent.com).
2. Сравнивает версию в `/etc/kernelli/version` с версией из манифеста.
3. Показывает «Что нового» и скачивает пакет `tar.zst` (GitHub Releases).
4. Проверяет SHA-256 и распаковывает пакет в `/` (с правами root через sudo/pkexec).
5. Запускает `update.sh` (post-apply) и предлагает перезагрузку.

В live-сессии (запуск с USB/DVD без установки) обновление устанавливается
в оперативную память и **пропадёт после перезагрузки** — для постоянного
обновления установите Kernelli OS на диск кнопкой «Установить Kernelli OS».

Дополнительно есть пункт **«Обновить пакеты Debian»** — обычный
`apt update && apt dist-upgrade`.

Автопроверка: через 30 секунд после входа в систему `kos-updater --check`
тихо проверяет сервер и показывает уведомление, если есть новая версия.

## Как это работает (для разработчика)

```
/etc/kernelli/version          ← текущая версия ОС (1.6.0)
/etc/kos-updater.conf          ← MANIFEST_URL (куда смотреть обновления)
/var/cache/kos-updater         ← скачанные пакеты
/var/log/kos-updater.log       ← журнал обновлений
/usr/bin/kos-updater           ← скрипт обновления (bash + zenity + python3)
```

Формат пакета обновления:

```
kerneliols-update-X.Y.Z.tar.zst
├── info.json          ← метаданные
├── update.sh          ← post-apply скрипт (необязателен)
└── usr/ etc/ ...      ← файлы с АБСОЛЮТНЫМИ путями (tar -C /)
```

Манифест `manifest.json` лежит в корне репозитория обновлений:

```json
{
  "channel": "stable",
  "version": "1.6.1",
  "date": "2026-01-15",
  "notes": "Что нового в этом выпуске...",
  "min_version": "1.6.0",
  "url": "https://github.com/<владелец>/<репозиторий>/releases/download/v1.6.1/kerneliols-update-1.6.1.tar.zst",
  "sha256": "<контрольная сумма пакета>"
}
```

## Как выпустить обновление 1.6.1 (пока нет своего сайта)

1. Создайте публичный репозиторий GitHub, например `KernelliOS/kerneliols-updates`.
2. Внесите изменения в payload-каталог:

   ```
   payload-1.6.1/
   ├── usr/bin/kos-updater          ← изменённые файлы ОС
   ├── usr/share/.../...            ← (пути как в системе)
   └── update.sh                    ← не обязателен
   ```

3. Соберите пакет и манифест:

   ```bash
   ./kernelli-os/scripts/make_update.py \
       --version 1.6.1 \
       --notes "Исправление меню обновления" \
       --dir ./payload-1.6.1 \
       --out ./dist
   ```

4. Загрузите `kerneliols-update-1.6.1.tar.zst` в **Releases** репозитория
   с тегом `v1.6.1` (Release → New release → Publish).

5. Обновите `manifest.json` в **корне репозитория** (url и sha256 уже готовы
   в `dist/manifest.json`):

   ```bash
   git clone https://github.com/lakky-os/kerneliols-updates
   cp dist/manifest.json kerneliols-updates/manifest.json
   cd kerneliols-updates && git commit -am "1.6.1" && git push
   ```

6. Всё. Системы 1.6.0 увидят обновление при следующей проверке
   (или сразу — «Обновление KernelOS» в Настройках).

Когда появится собственный сайт — достаточно поменять `MANIFEST_URL`
в `/etc/kos-updater.conf` (это тоже можно сделать пакетом обновления),
формат остаётся тем же.
