# Kernelli OS 1.6.2

Компактный live-дистрибутив Linux на базе Debian 13 (trixie), ядро 6.12.
Русский интерфейс, X11 (Openbox + tint2 + jgmenu), обновления через GitHub.

## Что нового в 1.6.2

1. **Надёжность обновителя**: две попытки загрузки манифеста (curl → wget,
   пауза 2 с) при нестабильной сети/Wi-Fi.
2. **min_version в манифесте**: сервер может задать минимальную версию ОС для
   автообновления; слишком старые системы получают внятное сообщение
   (скачать новый ISO) вместо молчаливого отказа.
3. **Тестируемость**: пути обновителя переопределяются переменными
   окружения (KOS_UPDATER_CONF, KOS_VERSION_FILE, …) — обновитель покрыт
   автотестом `scripts/test-kos-updater.sh`.
4. Сервер обновлений перенесён в репозиторий `lakky-os/kerneliols-updates`.

## Что нового в 1.6.0

1. **«Обновление KernelOS» в Настройках** — обновление системы без скачивания
   ISO-образа. Обновления приходят из GitHub-репозитория (пока у проекта нет
   своего сайта). См. `scripts/README-updates-RU.md`.
2. **Исправлена установка** — в 1.5.0 Calamares не запускался с ошибкой
   «Ошибка инициализации Calamares … не удалось загрузить модули: welcome@welcome».
   В 1.6.0:
   - добавлены все зависимости QML (qml6-module-qtquick-*),
   - создан каталог /etc/calamares/qml (Calamares 3.3 без него не стартует),
   - собственный брендинг `kernelli` (branding.desc + слайд-шоу),
   - полный набор конфигураций модулей (welcome, partition, users, …),
   - установка протестирована: все модули загружаются, приветственная страница
     работает (см. `installer-welcome-test.png`).
3. **Улучшения установщика**: офлайн-совместимый bootloader-config,
   очистка live-остатков в установленной системе (kos-installer-cleanup),
   удаление live-пользователя (removeuser), UEFI+BIOS загрузчики.
4. Обновление базовых пакетов Debian 13.8, ядро 6.12.122.

## Структура проекта

```
kernelli-os/
├── assets/                        — обои, логотипы, иконки (генерируются scripts/gen_assets.py)
├── config/
│   ├── usr/bin/kos-updater        — скрипт обновления ОС (zenity + python3)
│   ├── usr/bin/install-kernelli   — запуск установщика (sudo/pkexec)
│   ├── etc/                       — конфигурация ОС (os-release, locale, keyboard, …)
│   ├── etc/calamares/…            — КОНФИГУРАЦИЯ УСТАНОВЩИКА (см. ниже)
│   └── usr/lib/calamares/modules/ — фирменный модуль kos-installer-cleanup
├── scripts/
│   ├── make_update.py             — сборка пакета обновления + manifest.json
│   ├── README-updates-RU.md       — как выпускать обновления через GitHub
│   ├── test-kos-updater.sh        — автотест обновителя
│   └── gen_assets.py              — генератор ассетов
├── dist/
│   ├── payload-1.6.2/             — payload пакета обновления 1.6.2
│   └── manifest.json, kerneliols-update-1.6.2.tar.zst
├── desktop-boot-test.png          — скриншот загрузки (QEMU)
└── installer-welcome-test.png     — скриншот установщика
```

## Конфигурация Calamares (исправление welcome@welcome)

```
config/calamares/
├── settings.conf                  — последовательность модулей (show/exec/show)
├── branding/kernelli/             — branding.desc, logo.png, slide.png, slideshow.qml
│                                    (slideshowAPI: 2 — обязателен для Calamares 3.3)
├── qml/calamares/slideshow/       — БАЗОВЫЕ QML Calamares; БЕЗ каталога /etc/calamares/qml
│                                    установщик падает «Cowardly refusing to continue
│                                    startup without a QML directory»
└── modules/*.conf                 — welcome/locale/keyboard/partition/users/displaymanager/
                                     fstab/machineid/mount/packages/finished/unpackfs/
                                     bootloader/luksopenswaphookcfg/removeuser
```

Сборка (rootless, через proot): скрипты в `/home/z/my-project/kos-build/` —
`get-tools.sh`, `phase-a/b/c.sh`, `integrate.sh`, `finalize.sh`, `build-iso2.sh`.

## Состав системы

- База: Debian 13 (trixie), ~750 пакетов, ядро 6.12.122+deb13-amd64
- Рабочий стол: X11, Openbox, tint2, jgmenu, pcmanfm, lxterminal, mousepad
- Интернет: Firefox ESR (ru), NetworkManager + nm-applet
- Звук: PipeWire + WirePlumber + pavucontrol
- Установщик: Calamares 3.3.14 + kpmcore, grub-efi/shim, ext4/btrfs/xfs/f2fs, LUKS
- Обновление: kos-updater (GitHub), zenity, polkit
- Live: live-boot/live-config, автологин user (пароль live, sudo без пароля)
- Локаль: ru_RU.UTF-8, раскладка us+ru (Alt+Shift)

## Сборка ISO

ISO: `kerneliols-1.6.2.iso` (~1.0 ГБ, BIOS + UEFI, El Torito + isohybrid).
Загрузка проверена в QEMU: ядро → initramfs (live-boot) → systemd →
lightdm → автологин → рабочий стол Openbox/tint2 (`desktop-boot-test.png`).
