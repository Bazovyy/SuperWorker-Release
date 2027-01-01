# SuperWorker R69 — Live Viewer и чтение нескольких файлов

[Открыть последний релиз R69](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101)

R69 устраняет две проблемы:

- **Live Viewer:** убраны дублирующие системные кнопки Windows в заголовке окна. Собственные кнопки управления сохранены; окно по-прежнему можно перемещать и изменять по размеру.
- **read_multiple_files:** усечение отдельного файла по лимиту строк или байтов теперь отражается в общем уведомлении. Оно объясняет, как продолжить чтение через `read_file` с `offset/length` или `byteOffset`. Полностью прочитанные небольшие файлы не получают ложного предупреждения.

### Файлы релиза

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/SuperWorker-Setup.exe) — 368 029 187 байт.
- [SHA-256 Setup](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101-win-x64.zip) — 206 014 113 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101-win-x64.zip.sha256)
- [manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/manifest.json), [manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/manifest.sig).
- [install-runhub.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/install-runhub.ps1), [run-hub-install-core.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/run-hub-install-core.ps1), [uninstall-superworker.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-read-multiple-files-caption-controls-r69-20270101/uninstall-superworker.ps1).

### Проверки

- TypeScript build — PASS; профильные Node-тесты — 3/3 PASS.
- ChatGPTLive.Tests Debug — 345/345 PASS; Release — 344/344 PASS.
- Focused caption runtime — 1/1 PASS.
- Встроенный установщик `SuperWorker-Setup.exe --verify` — PASS.
- Подпись манифеста ECDSA P-256 и SHA-256 runtime ZIP проверены.

Runtime ZIP SHA-256: `d973d2136029cb49154b8dd18ca1de40748cb6ab207a82c3d67ad8f4d3b0beae`.

SuperWorker-Setup.exe SHA-256: `9386560e7548b729c10910149ea0aea7c249e68b24ead2f51208412aeb951885`.

Пакетный манифест сохраняет sourceCommit `4eb8bdf39c99a47c1ae6d61c7073201feabe8f9e` и sourceSnapshotSha256 `0ba560a3fd3bffb58d14314359adaedb114e091d852e0bd8c4144e1b80943e74`. Соответствующий опубликованный HEAD `Bazovyy/SuperWorker:main`: `db2cced8db3822c8151f8bb388f640d00747adc0`.

---

# SuperWorker R64 — короткое завершение установки AppAdapter

[Открыть последний релиз R64](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.7-appadapter-complete-y-r64-20261224)

R64 упрощает последний шаг установки AppAdapter. После успешного reload и read-only smoke-проверки Complete-AppAdapterInstall.ps1 просит только Y (также принимается yes) вместо ручного ввода COMPLETE <TransactionId>. Перед подтверждением показываются адаптер, версия и последствие: окончательное удаление резервных копий отката.

Проверки транзакции, принадлежности пакета, прав администратора, SHA-256 и локальной записи доверия выполняются до подтверждения и не ослаблены. Любой другой ответ прерывает завершение, оставляя резервные копии на месте. Формат адаптеров, разрешения и загрузчик не менялись. В публичном пакете только общие инструменты и шаблоны; пользовательские адаптеры не включаются.

### Файлы релиза

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/SuperWorker-Setup.exe) — 368 029 187 байт.
- [SHA-256 Setup](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/runhub-v0.3.7-appadapter-complete-y-r64-20261224-win-x64.zip) — 206 010 308 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/runhub-v0.3.7-appadapter-complete-y-r64-20261224-win-x64.zip.sha256)
- [Подписанный manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/manifest.json)
- [Подпись manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/manifest.sig)
- [install-runhub.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/install-runhub.ps1)
- [run-hub-install-core.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/run-hub-install-core.ps1)
- [uninstall-superworker.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-appadapter-complete-y-r64-20261224/uninstall-superworker.ps1)

Исходный коммит: [4bff988e](https://github.com/Bazovyy/SuperWorker/commit/4bff988e26c971b1cefa1bc75e8b6f0bd1d37939).

### Проверки

- TypeScript: сборка 943 файлов.
- Runtime dependency probe: 557 импортов через 180 модулей.
- AppAdapter transaction tests: 64/64 утверждения.
- test-app-adapter-runtime-package.js: PASS.
- Release acceptance: 40/41 тест; единственный сбой — известная с R63 циклическая инициализация StartProcessArgsSchema в test-run-hub-approval-purpose.js, вне изменений R64. Один symlink-тест пропущен из-за Windows EPERM.
- SuperWorker-Setup.exe --verify: PASS.
- Подпись ECDSA P-256, SHA-256 Runtime ZIP и Setup EXE проверены.

Установочный сценарий для последнего выпуска: [install.ps1](https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1).

Предыдущие выпуски: [R63](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.7-appadapter-trust-y-r63-20261224), [R62](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.7-generic-appadapter-r62-20261224).

---

## Архив: SuperWorker R35 — Desktop Commander 0.3.7

Итоговый выпуск SuperWorker с переходом на Desktop Commander 0.3.7 и накопленными исправлениями интерфейса, восстановления, сетевых маршрутов и установки.

Что изменилось:
- Интегрированы изменения Desktop Commander 0.3.7 при сохранении RunHub, Mailbox, хелперов, NOTE/JOURNAL, браузеров, управления Windows, Telegram и локальных согласований.
- Убрана неиспользуемая логика обработки команд без изменения защиты удалений, `git clean` и проверок конечных объектов.
- Сохранены поправки выравнивания JOURNAL, анимаций NOTE и экранов логотипа.
- Исправлена поставка обязательного `https-proxy-agent` и восстановление обоих указателей версий при неуспешной активации.

Проверено до публикации: TypeScript сборка; **342/342** теста Live Viewer; **15/15** целевых тестов процессов, безопасности и транспорта; **554** зависимости между **180** runtime-модулями; изолированная `PrepareOnly`; автономный `SuperWorker-Setup.exe --verify`; SHA-256 архива и независимая проверка подписи ECDSA P-256/SHA-256.

Исходники: [Bazovyy/SuperWorker — da040e93](https://github.com/Bazovyy/SuperWorker/commit/da040e9383acd9ff3ff731a9aef5f5eef0072bdc).

**Контрольные суммы:**
- Runtime ZIP: `fdd9faa5902b79a3951ab333ecea4a3249bbb8657e870604aa3403e809737cea`
- Standalone Setup EXE: `b27d373c2fd3ab38b30963b576ddff5c7dc17c390664cdb7e60603e92d140ae5`

Программа подготовлена для Windows x64. Активация R35 на основном компьютере выполняется интерактивным установщиком после резервирования предыдущей версии; установленная R34 на момент упаковки продолжала работать. Рабочий установщик поддерживает откат на R34.

Состав релиза: `SuperWorker-Setup.exe`, `SuperWorker-Setup.exe.sha256`, подписанный Runtime ZIP, `manifest.json`, `manifest.sig`, `install-runhub.ps1` и файлы проверки.


### Скачать R35

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/SuperWorker-Setup.exe)

- [Контрольная сумма Setup](
https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220
/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/runhub-v0.3.7-combined-r35-20261220-win-x64.zip)
- [Контрольная сумма Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/runhub-v0.3.7-combined-r35-20261220-win-x64.zip.sha256)
- [Подписанный manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/manifest.json)
- [Подпись manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/manifest.sig)
- [Скрипт установки install-runhub.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.7-combined-r35-20261220/install-runhub.ps1)

Проверенные публичные файлы доступны также на странице [последнего релиза](https://github.com/Bazovyy/SuperWorker-Release/releases/latest).

---

## Архив: кандидат SuperWorker R26 — псевдографический логотип и обновлённый JOURNAL

[Предварительный выпуск R26 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217)

Историческая запись: на момент публикации R26 ещё не был назначен последним стабильным выпуском; после проверки и установки вышли последующие релизы.

### Файлы выпуска

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/SuperWorker-Setup.exe) — 363 859 459 байт.
- [SHA-256 установщика](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217-win-x64.zip) — 201 843 866 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217-win-x64.zip.sha256)
- [manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/manifest.json)
- [manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/manifest.sig)
- [install-runhub.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-ascii-logo-journal-08667b90-r26-20261217/install-runhub.ps1)

### Изменения

- На экранах состояний вместо растянутой надписи SUPERWORKER используется псевдографический знак из ANSI-графики с прозрачным фоном и анимированным бирюзово-синим переливом.
- JOURNAL остаётся без визуального контейнера; оформление записей сохранено, время, название операции и статус сбалансированы в одной строке.
- OK и ERR приведены к одинаковому размеру и начертанию; LIVE выровнен по вертикали с заголовком.
- Длинные названия вызовов инструментов заменены короткими смысловыми подписями; полное имя остаётся доступно в подсказке.
- Завершающий блик NOTE стал единым горизонтальным проходом по тексту и учитывает прокрутку.

### Проверки

- Live Viewer Release: 331/331 тест пройдено.
- Runtime package: 13 318 файлов, 519 047 762 байта.
- Проверка зависимостей: 495 связей импорта в 164 модулях.
- Подпись манифеста: ECDSA P-256 / SHA-256, ключ `release-2026-10`.
- Встроенная проверка `SuperWorker-Setup.exe --verify`: `VERIFY_PASS`.
- SHA-256 Runtime ZIP: `e055ee3242a72992aa6ea231d3fc0dc65064882776c7de10cb9de2680e81f691`.
- SHA-256 Setup EXE: `aa42adb40545d6a8199dc389cd77019b7a102c88a2b1bb57cb492174c4e8668c`.

### Исходники

- [Bazovyy/SuperWorker](https://github.com/Bazovyy/SuperWorker), коммит [08667b90](https://github.com/Bazovyy/SuperWorker/commit/08667b90db8d6f61e5159e05a8defce1f4960350).
- SHA-256 снимка исходников: `1c258dea8a1ffc77cec4381a95821bb65f16a673bc09b451eadc14450b064561`.

---

# SuperWorker — установка на Windows x64

## Кандидат SuperWorker R25 — компактные экраны и восстановленные визуальные контракты

[Предварительный выпуск R25 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216)

Историческая запись: на момент публикации этого кандидата последним стабильным выпуском оставался R22; позднее вышли последующие релизы.

### Файлы выпуска

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/SuperWorker-Setup.exe) — 363 838 979 байт.
- [SHA-256 установщика](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216-win-x64.zip) — 201 826 120 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216-win-x64.zip.sha256)
- [manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/manifest.json)
- [manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/manifest.sig)
- [install-runhub.ps1](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-compact-run-screens-7ec5f1b9-r25-20261216/install-runhub.ps1)

### Изменения

- JOURNAL снова без прямоугольного контейнера; исходная геометрия META и расположение метаданных сохранены.
- Восстановлен исторический рисунок SUPERWORKER и исходный Consolas в экранах состояний.
- Блик NOTE движется по единой абсолютной траектории после завершения появления текста, а не анимирует случайные слова по отдельности.
- Экраны READY/STARTING/CLOSED стали компактнее: надпись больше не растягивается почти от края до края, центрирование и исходный рисунок сохранены.

### Проверки

- Live Viewer: 328/328 тестов в Debug и 328/328 в Release.
- NOTE completion sweep: 5/5; реальный WPF-превью трёх экранов состояний.
- Setup: `SuperWorker-Setup.exe --verify` — `SETUP_VERIFY=PASS`.
- Runtime dependency probe: 495 проверенных связей импорта в 164 модулях.
- Подпись манифеста: ECDSA P-256 / SHA-256, ключ `release-2026-10`; проверка подписи пройдена.

### Исходники и контрольные суммы

- [Bazovyy/SuperWorker](https://github.com/Bazovyy/SuperWorker), коммит [7ec5f1b9](https://github.com/Bazovyy/SuperWorker/commit/7ec5f1b94677607a1bb5dd5f2d94e4ebd658099a).
- SHA-256 снимка исходников: `d20bae9201247a397ed9ce12d7499a77ca89f90bb9255f95eb15e85aff2e17fc`.
- SHA-256 Runtime ZIP: `3f794d73aa27d08322274df672a14a0864eaf424a41b59f6d0b375b9c4742386`.
- SHA-256 Setup EXE: `32ceedcf4f82fd4c61c6298e71ff8514a4e75757ae934ebcf295025f69a5e428`.

---
## Кандидат SuperWorker R24 — единый JOURNAL и блик завершения NOTE

[Предварительный выпуск R24 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216)

R24 опубликован как предварительный выпуск. Стабильный канал `releases/latest` остаётся на R22 до установки и проверки кандидата.

### Файлы выпуска

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/SuperWorker-Setup.exe) — 363 838 979 байт.
- [SHA-256 установщика](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216-win-x64.zip) — 201 825 691 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216-win-x64.zip.sha256)
- [manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/manifest.json)
- [manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-unified-journal-note-glint-076d1a02-r24-20261216/manifest.sig)

### Изменения

- Отдельная строка META убрана; JOURNAL занимает её место и объединяет события, время, статус и вывод.
- Нижняя геометрия объединённой панели упрощена до одной линии.
- Manrope используется в основном интерфейсе; Consolas сохранён для журнала и всех текстовых элементов больших экранов SUPERWORKER.
- Завершение NOTE сопровождается широким холодным световым бликом, который проходит по тексту по единой горизонтальной траектории и не подсвечивает фон кодовых блоков.

### Проверки

- Live Viewer: 327/327 тестов в Debug и 327/327 в Release.
- Целевые тесты блика NOTE: 5/5.
- Setup: `SuperWorker-Setup.exe --verify` — `VERIFY_PASS`.
- Runtime dependency probe: 495 импортных связей в 164 модулях.
- Подпись манифеста: ECDSA P-256 / SHA-256, проверена ключом `release-2026-10`.
- Предпросмотр 1920×1080 не меняет фокус и не сворачивает другие окна.

### Исходники

- [Bazovyy/SuperWorker](https://github.com/Bazovyy/SuperWorker), коммит [076d1a02](https://github.com/Bazovyy/SuperWorker/commit/076d1a0273c371e6997cfff81048bfb828339ac3).
- SHA-256 исходного снимка: `ebec2bf64fedc204710faac8e76ea135e252441c67440e6823d91689bee87902`.
- SHA-256 Runtime ZIP: `9b456494ed12263bc69371fdb74c26a441a63b90a9c4faaec1dd1a14d397b96d`.
- SHA-256 Setup EXE: `68f7da5c11c0d87bdcbdd9da44415d6ef4ee3eb9e88c6dededf3b01091223107`.

## Последний релиз — SuperWorker R22

[Открыть релиз R22](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216)

В R22 доведена анимация NOTE после проверки на реальном длинном сообщении: текст раскрывается заметно медленнее, небольшими порциями, с естественными паузами на пунктуации. Также включены исправления Live Viewer и установщика.

- **NOTE:** интервал анимации 45 мс, 1–3 текстовых элемента за шаг; паузы после знаков конца предложения увеличены.
- **META:** горизонтальные линии приближены к строкам, вертикальные разделители отцентрованы между полями.
- **NOTE-бейджи:** надписи центрируются по горизонтали и вертикали.
- **Stop:** цвет текста совпадает с крестиком компактной кнопки.
- **Установщик:** восстановлена поддержка `KeepRollbackArtifacts`; резервные копии загрузчика и UserBrowser сохраняются при активации.

### Файлы

- [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/SuperWorker-Setup.exe) — 363 703 811 байт.
- [SHA-256 установщика](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/SuperWorker-Setup.exe.sha256)
- [Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216-win-x64.zip) — 201 687 670 байт.
- [SHA-256 Runtime ZIP](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216-win-x64.zip.sha256)
- [manifest.json](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/manifest.json)
- [manifest.sig](https://github.com/Bazovyy/SuperWorker-Release/releases/download/runhub-v0.3.1-admin-live-inprocess-1d9f9e98-r22-20261216/manifest.sig)

### Проверка и происхождение

- Исходный репозиторий: [Bazovyy/SuperWorker](https://github.com/Bazovyy/SuperWorker), коммит [1d9f9e98](https://github.com/Bazovyy/SuperWorker/commit/1d9f9e983682a7740f4a66eff6a46353d2905aac).
- SHA-256 исходного снимка: `3d28c59b8db46e7813d1e5a256f33357e49d05fb505e89a4158043db574ded35`.
- SHA-256 Runtime ZIP: `0e03291f86806d6c1ab01bf2632661cb1a1da71903f0606ebb8ee1ad169e33ef`.
- SHA-256 Setup EXE: `8ec9767b7f60f4ba371ff868ef595fa2af3fb5c8bc7c7ddbe7ae41bc57bc9d59`.
- Подпись манифеста: ECDSA P-256 / SHA-256, ключ release-2026-10.
- Live Viewer: **306/306 тестов** в Debug и Release; Release build — 0 предупреждений и 0 ошибок.
- Проверка скорости NOTE: 2 000 символов, не более 100 видимых за первые 500 мс.
- Установщик: подпись, staged package и активация R22 — PASS; R21 сохранена для отката.

Полный набор Node-тестов в этом релизном проходе не запускался; полный прогон не объявляется успешным.


## Последний релиз — R13: первое открытие Admin без перехвата фокуса

- **Релиз:** [R13 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
)
- **Исходный коммит:** [43042cbf](https://github.com/Bazovyy/SuperWorker/commit/43042cbf39851dab10f320c4f77fb9e3ce1fc7eb), ветка fix/browser-live-note-20261212
- **SHA-256 исходного снимка:** 29bb6d7807122788c9e36cac5267232ea87e1912037b5e611eeed9ee22b4f808
- **SHA-256 runtime-архива:** 2562114ac718e8094e625c0bb5de54e764e32bb156ea6bf9142ec91f4663ae36
- **SHA-256 SuperWorker-Setup.exe:** 6f4c6cb3246e47aef2b4dc15a17f1966f5a6595259ac163f8498aeda9c4131c8

### Исправления

- Первое открытие Admin через Live теперь поднимает его выше Live в обычном Z-order, не перехватывая фокус.
- Для первого показа отключена автоматическая активация; поднятие окна выполняется через SetWindowPos с SWP_NOACTIVATE.
- Повторное открытие и восстановление свёрнутого Admin используют тот же неактивирующий путь.
- Открытие Admin через трей сохраняет прежнее поведение с активацией.
- Topmost и принудительный Focus не используются.

### Проверки

- RunHub.Tests: **221/221 PASS**.
- Проверки Admin/Live переведены на статический анализ исходников: тесты не создают окна и не переключают фокус.
- Runtime-архив: 201 883 316 байт.
- SuperWorker-Setup.exe: 363 896 323 байта.
- Подпись ECDSA P-256; встроенная проверка установщика: VERIFY_PASS.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/download/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/download/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
/SuperWorker-Setup.exe.sha256).

**[Скачать runtime-архив](https://github.com/Bazovyy/SuperWorker-Release/releases/download/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
-win-x64.zip)** · [Манифест](https://github.com/Bazovyy/SuperWorker-Release/releases/download/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
/manifest.json) · [Подпись](https://github.com/Bazovyy/SuperWorker-Release/releases/download/
runhub-v0.3.1-live-admin-noactivate-43042cbf-r13-20261214
/manifest.sig).
## Последний релиз — R12: исправление передачи фокуса Admin

- **Релиз:** [R12 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-live-admin-zorder-c05fe6cf-r12-20261214)
- **Исходный коммит:** [c05fe6cf](https://github.com/Bazovyy/SuperWorker/commit/c05fe6cf9ecb1365e79af6bab80c07e29a4ab286), ветка fix/browser-live-note-20261212
- **SHA-256 снимка исходников:** ca45d627730bb60bd1d6cdcb81668ccbf198b435a9099358d3545b333efdb81c
- **SHA-256 архива:** 07c76185e9ddf4af18d37e3c3636578e4b7d21934c66ed76196c0457a5d6534b
- **SHA-256 установщика:** b6dacde0c2a18be5b40cf4819eb09b589b2532ce3d3c0e47ba5210e27f7788b2

### Изменения

- Исправлено открытие Admin из меню Live: передача управления больше не ждёт DispatcherPriority.ApplicationIdle, из-за которого запрос мог приходить после истечения разрешённого Windows времени активации другого окна.
- Live отдаёт управление Admin, временно снимая собственный Topmost; преждевременное событие активации не возвращает закрепление до завершения передачи.
- Admin остаётся обычным окном без принудительного Topmost и лишнего Focus().
- Упаковщик теперь принимает как чистые, так и изменённые снимки исходников, при этом сверяет SHA-256 и одинаковые метаданные основного приложения и Live Viewer.

### Проверки

- Live Viewer: 313/313 тестов без активации окон; offscreen WPF-проверки — 4/4.
- RunHub: 220/220 тестов без активации окон.
- Admin Window activation: 1/1 (проверено отдельно до ограничения на тесты с переключением фокуса во время игры).
- Упаковка: проверены чистый и изменённый снимки, несовпадающие метаданные отклоняются; четыре дополнительных контракта упаковки прошли.
- Проверка графа зависимостей: 494 достижимых импортных ребра в 164 модулях RunHub.
- Подпись ECDSA P-256 создана; SuperWorker-Setup.exe --verify завершился VERIFY_PASS.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

---

## Последний релиз — R11: исправление активации окон Live и Admin

- **Релиз:** [R11 на GitHub](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-live-admin-focus-1a3e15bf-r11-20261214)
- **Исходный коммит:** [1a3e15bf](https://github.com/Bazovyy/SuperWorker/commit/1a3e15bf3e958a390af6d4e98f62e57ad32efc0c), ветка fix/browser-live-note-20261212
- **SHA-256 снимка исходников:** bd73e4dd8b31e607aeba9fc3449b0020caf320ef44933f26c8476f9e3c80e771
- **SHA-256 архива:** 5aefa2bdb2f386ff06ebec94f33cca9f887d2c3c698bbf32cf56f54248861fec
- **SHA-256 установщика:** 969ec3d9c9f2e96d3a3e2aa1d31f1a0fa6f0b01235cb885966b12c9c8633e179

### Изменения

- Админка использует обычную активацию окон Windows — без принудительного Topmost и лишнего вызова Focus().
- Live больше не меняет Topmost, чтобы принудительно поднять окно при активации.
- Если Live закреплён поверх остальных окон, при открытии Admin он временно снимает закрепление и восстанавливает его при возвращении в Live.
- Ручное закрепление Live осталось доступно.
- Добавлены регрессионные тесты активации окон и многоразрядных маркеров списков в NOTE.

### Проверки

- RunHub Release: **221/221 тестов пройдено**.
- Live Viewer Release: **316/316 тестов пройдено**; известный чувствительный к таймингам тест анимации статуса проверен отдельно — **1/1**.
- Список из 12 пунктов при ширине 278 DIP: основной текст и переносы выровнены, разброс измерений — 0,003 DIP.
- git diff --check: успешно.

## Последний релиз — 14 декабря 2026 года

**[SuperWorker v0.3.1 — компактные вертикальные интервалы NOTE и бейджи ChatGPT](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-note-badges-lists-20c328d2-r10-20261214)** — для Windows x64.

Сборка из ветки fix/browser-live-note-20261212, исходный commit 20c328d20f08d3b928dfd3436bda8559e5318926. Снимок исходного дерева SHA-256: d3bcc8ada4ce6fd04734643f8a26ce72379c92d55b2e4ae6ef622a288b7adf5e.

- NOTE: все четыре сочетания обычного текста и бейджей выровнены по вертикали; зазор около 10 DIP, максимальное расхождение 0,33 DIP при 192 DPI.
- Бейджи сохраняют фирменную палитру SuperWorker, форму и размеры; естественная высота строки предотвращает наложение продолжения текста на плашку.
- Списки: сохранены единая колонка текста, правильный отступ маркеров и переносы по тексту пункта.
- Проверки: полный ChatGPTLive.Tests 314/314 PASS; четырёхсторонний пиксельный WPF-тест 1/1 PASS.
- Подпись манифеста ECDSA P-256 проверена; SuperWorker-Setup.exe --verify вернул SETUP_VERIFY=PASS.

SHA-256 архива: a43f5a7ed26212463aeaf02600c75a2f854f1acc4dddf4ee19bacf425d75fff2.
SHA-256 SuperWorker-Setup.exe: 976099d183926a682a53f99528c40994786ba144e0e68f95a852705670f38b40.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Предыдущий релиз — 13 декабря 2026 года (R9)

**[SuperWorker v0.3.1 — бейджи NOTE в стиле ChatGPT и выравнивание списков](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-note-badges-lists-23c79bb9-r9-20261213)** — для Windows x64.

Сборка из ветки `fix/browser-live-note-20261212`, исходный commit `23c79bb92d4a4936f1d3c038c4523138e9f5c16d`. Снимок исходного дерева SHA-256: `2bfe93ec1d5b5cb5ad86996d0622dddd4e9b8533df32cbcf8237c0d1c5bcc56a`.

- NOTE: бейджи получили компактную капсульную геометрию в стиле ChatGPT; существующая семантическая цветовая палитра SuperWorker сохранена.
- Бейджи используют естественные метрики строки и корректное вертикальное выравнивание в абзацах, заголовках, списках, цитатах и вложенном Markdown.
- Списки: общий отступ маркеров, единая колонка текста, измерение ширины многозначных номеров и переносы по тексту пункта.
- Проверки: MarkdownFlowRenderer 43/43 PASS; остальные тесты 311/311 PASS. Полный набор дважды дал 311/312 из-за нестабильного WPF-теста анимации `StreamStatusShimmerRuntimeTests.CompiledMainWindowSweepsTheExistingStatusGlyphForSuccessAndError`; его исходник не менялся.
- Подпись манифеста ECDSA P-256 проверена; встроенная и независимая проверка `SuperWorker-Setup.exe --verify` вернули VERIFY_PASS.

SHA-256 архива: `647945730102851b5af74d4dc0c13c10380d3f61ac432fafeea72808027ae759`.
SHA-256 `SuperWorker-Setup.exe`: `01b12d1526f5ecb9647bdcb373b2f9b6c1a3158a553d1735e20f0b9cc3323334`.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Предыдущий релиз — 12 декабря 2026 года (R5)

**[SuperWorker v0.3.1 — исправление загрузки изображений NOTE](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-browser-live-note-c5e022cb-r5-20261212)** — для Windows x64.

Исправлена загрузка удалённых изображений в NOTE при работе через Mihomo fake-IP: DNS A/AAAA разрешается через DNS-over-HTTPS по существующему прокси ModelBrowser, адреса проверяются и фиксируются для TLS-соединения.

## Более ранний релиз — 12 декабря 2026 года (R4)

**[SuperWorker v0.3.1 — исправление отступов списков NOTE и навигация каретки в админском окне](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-browser-live-note-c5e022cb-r4-20261212)** — для Windows x64.

Сборка из `fix/browser-live-note-20261212`, исходный commit `2da6797cc81a78a58e2ff8aea1cb650ea42d0f9f`. Снимок исходного дерева SHA-256: `6766e228ec78250f7003caba4b3d6be6b965ebf3fcdd3b791990b40d31ea8b3d`.

- NOTE: убран дополнительный левый отступ нативного WPF `List`. Маркер начинается у края документа, текстовый отступ измеряется один раз, переносы выравниваются по тексту пункта.
- Админское поле переписки: `↑` на первой визуальной строке переносит каретку в начало записи, `↓` на последней — в конец. Обычная навигация по промежуточным строкам и сочетания клавиш с модификаторами сохранены.
- Включает R3: передача в NOTE того же оригинала изображения, что отображён в ChatGPT; безопасный WebP; `get_settings` / `set_settings` ModelBrowser; захват команд и результатов `dc-model` в Live Viewer.
- Проверки: Live Viewer 304/304 PASS (один известный базовый тест анимации исключён); RunHub 221/221 PASS; сборка полного пакета PASS; подпись манифеста PASS; встроенный `SuperWorker-Setup.exe --verify` PASS; проверка подготовленного релиза установщиком PASS.
- Runtime: 12 772 файла.

SHA-256 архива: `50ce57e2ca2515d67331582df1570c175b01aee3d9a719892e9b3c715f5a0a1c`.
SHA-256 `SuperWorker-Setup.exe`: `9bf7a15965eb384ffa8cafa4bb3cf5b06bd7f8c3f2ed1ca600cd3866fc3290ba`.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).
## Более ранний релиз — 12 декабря 2026 года (R3)

**[SuperWorker v0.3.1 — точные изображения в NOTE, списки и настройки ModelBrowser](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-browser-live-note-c5e022cb-r3-20261212)** — для Windows x64.

Релиз собран из рабочей ветки `fix/browser-live-note-20261212`. Базовый исходный commit: `c5e022cbe221b4c54c9f65a7a61afdaa48f69676`; снимок исходных изменений SHA-256: `0f98d77f48cba0dcc83617d778ef9d9c7ac53d5b25cdcc5bc8621d540cf94e63`.

- NOTE отображает тот же оригинал, что и ChatGPT: один результат поиска, `AsyncImage ref` и точный публичный HTTPS `Image URL` этого же результата. Повторный поиск и подмена изображения не нужны; если публичного URL нет, оригинал не подменяется другим.
- Поддержан безопасный показ WebP; сохранены ограничения для HTTP, локальных и частных адресов и небезопасных перенаправлений.
- Маркеры списков рассчитываются по реальной ширине символов; маркированные и нумерованные списки используют общий минимальный отступ, переносы выравниваются по тексту, двузначные номера расширяют колонку только при необходимости.
- ModelBrowser получил `get_settings` и `set_settings` для звука, масштаба, контекстных меню, строки состояния, управления масштабом и клавиш браузера.
- Исправлена регистрация команд и результатов `dc-model` в Live Viewer.
- Проверки: Live Viewer 304/304 PASS (один известный базовый тест анимации исключён); ModelBrowser 227/227 PASS; TypeScript build и профильные тесты упаковки PASS.

SHA-256 архива: `bb814f9673a655e0b0e8bd2b74089721761d6040eefd076117d22558b1d4b7f1`.
SHA-256 `SuperWorker-Setup.exe`: `1beeae2c6eb2972e988e1cb7d1c976f201a8cd7d6b2fc1b41157817aa90720ff`.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).
## Предыдущий релиз — 11 декабря 2026 года

**[SuperWorker v0.3.1 — исправление правой кромки индикатора NOTE](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-note-unread-edge-c5e022cb-r2-20261211)** для Windows x64.

Сборка подготовлена на основе коммита `c5e022cbe221b4c54c9f65a7a61afdaa48f69676` и контрольной суммы исходного снимка SHA-256 `e3af00ea6e7a36db3602b3e6977b3eae01509190dafeee380763c58e043c5efb`. Изменения исходников опубликованы в приватном репозитории: [коммит c5e022cb](https://github.com/Bazovyy/SuperWorker/commit/c5e022cbe221b4c54c9f65a7a61afdaa48f69676).

- Live Viewer NOTE: устранено затемнение правой кромки индикатора непрочитанных заметок. Родительская панель выравнивается по физическим пикселям, исходная ширина индикатора 4,5 DIP сохранена.
- Проверки: ChatGPTLive.Tests 296/296; подпись манифеста проверена публичным ключом; встроенная проверка SuperWorker-Setup.exe --verify — PASS.
- Подписанный архив: SHA-256 `7ae72b3e71c122c9a70ff7f234bc74e21ddca2e5806283200c534040850ce4dc`.
- Установщик SuperWorker-Setup.exe: SHA-256 `fb07f7616eab13eb8239c61c86f5d499dcad8f905b72c163139a216ca69a1b05`.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Предыдущий релиз — 11 декабря 2026 года

**[SuperWorker v0.3.1 — NOTE, DIL и оформление бейджей Live Viewer](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-note-dil-badges-ee310689-20261211)** для Windows x64.

Сборка подготовлена на основе коммита ee31068961aaf506f3c5a0265332ad23709908a5 с отпечатком исходного дерева SHA-256 0d67815fb9cf4dc3992ae3a464cd8118a10e7798bb20fd763ef5a2cd5cb1f696. Итоговые изменения зафиксированы в приватном репозитории: [коммит a6f5cfb3](https://github.com/Bazovyy/SuperWorker/commit/a6f5cfb39282fae97179e6c6327db334d9a1b3ba).

- NOTE: индикатор непрочитанных сообщений получил корректную ширину и центрирование в отдельном поле.
- DIL: ссылки Link внутри элементов Markdown-списков остаются кликабельными; для query-only AsyncImage показывается понятная заглушка поиска.
- Бейджи: отдельные тёмные палитры для статусов, контраст текста не ниже WCAG AA; семантические цвета текста и подсветки не смешиваются с цветами бейджей.
- Текст бейджей оптически центрирован; ширина Live Viewer по умолчанию согласована с раскрытым окном — 1249 DIP.
- Проверки: ChatGPTLive.Tests 296/296; git diff --check и встроенная проверка SuperWorker-Setup.exe --verify — PASS.
- Подписанный архив: SHA-256 4ef38a9deb81332a71f994ed5ad262152936c2ed4576de3cf64c332c3827f10e.
- Установщик SuperWorker-Setup.exe: SHA-256 290cbf9268bcd132ac9ee630cfd7fd5629b8675b4356afafeb8940e0139a36ad.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Более ранний релиз — 11 декабря 2026 года

**[SuperWorker v0.3.1 — NOTE, Telegram и восстановление сетевых маршрутов](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-live-note-telegram-79027e65-20261211)** для Windows x64.

Сборка подготовлена на основе исходного коммита 79027e65c57d03eb6e261938a3716ebaf9ea5af1 с отпечатком исходного дерева SHA-256 afb860a175544b902f6778305949b329823cbe13f2f2bcf9c0c51f8c22021308. Итоговое дерево исходников опубликовано в приватном репозитории: [коммит ee310689](https://github.com/Bazovyy/SuperWorker/commit/ee31068961aaf506f3c5a0265332ad23709908a5).

- Live Viewer NOTE: разбор и отображение DIL-компонентов Entity, AsyncImage и Link, включая вложенные ссылки и Markdown.
- Безопасная загрузка изображений: только публичные адреса, повторная проверка DNS и перенаправлений, ограничение размера ответа 5 МиБ.
- Telegram: более надёжная доставка длинных карточек согласования, защита от повторной отправки неоднозначных частей, отключение действий при неполной доставке и обработка 429 retry_after.
- Сеть: улучшены проверки здоровья маршрутов Telegram и восстановление управляемого Mihomo; проверка Remote MCP учитывает ответы HTTP-приложения.
- Проверки: ChatGPTLive 285/285; NetworkTransport 146/146; RunHubLauncher 133/133; Node.js 453 PASS, 0 FAIL, 9 SKIP; безопасная загрузка изображений 6/6; TypeScript build и проверка установщика PASS.
- Подписанный архив: SHA-256 85b59d6230e930d4b9990d3b9f9e84468e9a928d32908d419faf8fe34d90a57c.
- Установщик SuperWorker-Setup.exe: SHA-256 89b2728cec878df1cadce30f1b0ba1eec04f09e0e40ccd276a6b53e23ba80c7b.

**[Скачать SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)** · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

Примечание: естественное отключение внешнего VPN в рабочей сети не имитировалось; восстановление маршрутов проверено автоматическими тестами.


## Предыдущий релиз — 9 декабря 2026 года

**[SuperWorker v0.3.1 — управление играми и окна Model Browser](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-game-input-webview2-79027e65-20261209)** для Windows x64.

Исходный коммит SuperWorker: 79027e65c57d03eb6e261938a3716ebaf9ea5af1.

- dc-gui и ControlSession передают клавиатурные нажатия и клики с управляемой длительностью holdMs, чтобы приложения, опрашивающие состояние ввода по кадрам, успевали их получить.
- Клавиши key_press и hotkey отправляются через Windows SendInput со скан-кодами, включая расширенные клавиши.
- Model Browser перехватывает NewWindowRequested: обычный HTTP(S)-адрес открывается в существующей защищённой поверхности, а не во всплывающем окне Microsoft Edge WebView2.
- Проверки: RunHubControlSession.Tests 111 PASS, ModelBrowser.Tests 218 PASS, 13 новых профильных тестов, npm ci, TypeScript build, schema-check и security boundary PASS.

Ограничение: SendInput не является аппаратным HID; игры, принимающие только Raw Input от настоящего устройства или блокирующие синтетический ввод, могут его игнорировать. Реальный запуск игры для приёмки не проводился.

## Предыдущий релиз — 6 декабря 2026 года

**[SuperWorker v0.3.1 — восстановлена штатная анимация сворачивания окна Live Viewer](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-live-animation-c8c2a382-20261206)** для Windows x64.

Исходный коммит: c8c2a3821d2db9151f7ca8481144a5c374cd3e9c.

- Live Viewer: восстановлена штатная анимация сворачивания и восстановления окна Windows при сохранении собственной панели заголовка и отключённых Aero-кнопок
- Telegram и маршрутизация Telegram не менялись

Проверки релиза: 272/272 теста Live Viewer; 494 зависимости по 164 модулям RunHub; подпись манифеста; встроенная проверка SuperWorker-Setup.exe --verify


Публичный установщик SuperWorker. В этом репозитории нет приватного Publisher, Private Pool, ключей или паролей.

## Установка

В PowerShell:

```powershell
irm https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1 | iex
```

Скрипт скачивает [последний установщик](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe) и [контрольную сумму SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256), проверяет файл и запускает его со стандартным запросом Windows UAC.

## Выпуск — 5 декабря 2026 года

**[SuperWorker v0.3.1 — доступ модельного браузера к локальным устройствам](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-lan-access-2d6e06ff-20261205)** для Windows x64.

Исходный коммит SuperWorker: `2d6e06ffdc110def2b2406df101ff841cdcef4c7`.

Модельный браузер теперь может открывать локальные адреса по прямому маршруту (DIRECT) после явного запроса пользователя. Для команды `dc-model navigate` предусмотрен параметр `allowLocalNetwork:true`. Разрешение действует только для выбранного числового IP-адреса или `localhost` в текущей сессии браузера; прочие локальные адреса по-прежнему защищены. Поддерживаются частные IPv4-сети, IPv6 ULA и loopback. При следующей явной навигации на публичный сайт восстанавливается обычный маршрут.

Подписанный архив, установщик и контрольные суммы SHA-256 проверены. Исполняемый файл установщика проходит `--verify`.
## Текущая версия — 5 декабря 2026 года

**[SuperWorker v0.3.1 — восстановление UI Automation](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-uia-watchdog-6882ef8d-20261205)** для Windows x64.

Исходный коммит SuperWorker: `6882ef8d7184752f7a1e2b336d17d8e7b746bcb4`.

- ControlSession отслеживает длительность операций UI Automation, очередь и прогресс обхода элементов.
- Долгое чтение интерфейса отделено от потери соединения; тайм-аут одного запроса не сбрасывает остальные запросы.
- При длительной неотзывчивости STA выполняется проверка через сам STA, затем предусмотрено локальное восстановление ControlSession. Изменяющие состояние действия не прерываются и автоматически не повторяются.
- Используется существующий надзорный механизм, без нового сервиса.

Проверены 106 тестов ControlSession (1 пропущен), 208 тестов RunHub, сборка TypeScript и профильные проверки Node.js. Архив снабжён подписанным манифестом и SHA-256; установщик проверен в режиме `--verify`. Реальное бесконечное зависание системного вызова в рабочей установке не воспроизводилось.

## Предыдущая версия — 2 декабря 2026 года

**[SuperWorker v0.3.1 — Telegram и Live Viewer](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-telegram-pacing-fc057f7d-20261202)** для Windows x64.

Исходный коммит SuperWorker: `fc057f7d81f2a6b5f2d519fdd458dc5a875c5a66`.

### Исправления

- Telegram: исходящие сообщения и правки карточек ограничены одной операцией раз в две секунды на чат. Сообщения оператора и клавиатура обслуживаются раньше устаревших правок.
- Telegram: повторные одинаковые правки объединяются; ожидающее обновление одной карточки заменяется последней версией. Исторические завершённые карточки обрабатываются по одной, чтобы не блокировать переписку.
- Telegram: соблюдается `429 retry_after` с сохранением ограничения между перезапусками, без повторного спама. Входящие сообщения и подтверждения нажатий не блокируются очередью отправки.
- Telegram: восстановление сообщения о запуске SuperWorker, клавиатуры после отвязки устройства и обработки уведомлений.
- Live Viewer: активные команды закрепляются без численного ограничения; после двух минут отсутствия активности строка переходит в историю без ложной отметки об успешном завершении. Поздний результат по-прежнему обновляет исходную запись.
- Установщик: исправлена ложная ошибка завершения из-за разных временных каталогов при повышении прав Windows UAC.

Проверено: 11 наборов тестов Telegram, 250 тестов Live Viewer, 6 сценариев отчёта установщика.

## Предыдущая версия — 1 декабря 2026 года

**[SuperWorker v0.3.1 — закрепление выполняющихся команд](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-command-pins-f0656c74-20261201)** для Windows x64.

В Live Viewer выполняющиеся команды остаются закреплёнными внизу журнала: новые записи появляются выше них. Если запущено несколько команд, группа закрепляется снизу вверх по очередности запуска; после завершения строка выходит из закрепления. Сохранены исправления подключения, автоматического запуска NetworkTransport и уведомления оператора Telegram о старте SuperWorker.

Проверки: 248 тестов Live Viewer, 127 тестов запуска, TypeScript и профильные Telegram-тесты. Коммит исходников f0656c74. Публичный установщик не включает Publisher Bot и Private Pool.

## Предыдущий выпуск — 1 декабря 2026 года

**[SuperWorker v0.3.1 — связь и уведомление о запуске](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-status-operator-3d819312-20261201)** для Windows x64.

Исправлены состояния в блоке «Контекст»: отсутствие удалённого MCP больше не отображается как восстановление прерванного рана. Системный запускатель может восстановить остановленную службу NetworkTransport, а проверка доступности VPN-маршрута корректно учитывает ответ сервера.

Операторский Telegram-бот отправляет «SuperWorker запущен.» один раз на запуск ядра, без повторов при переподключении бота. Сообщение не зависит от запуска отдельных чатов и не меняет клавиатуру.

Проверены 245 тестов Live Viewer, 127 тестов запускателя и профильные тесты Telegram. Коммит исходников: 3d819312. Publisher Bot и Private Pool не включены в публичный установщик.

## Предыдущий выпуск — 1 декабря 2026 года

**[SuperWorker v0.3.1 — исправление анимаций Telegram](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-telegram-context-ef4bf5dd-20261201-0408)** для Windows x64. Установщик доступен в разделе Releases и по постоянной ссылке на последнюю версию выше.

Карточки клиентского бота уведомлений в области Context теперь появляются один раз и плавно исчезают перед сменой содержимого. Повторные обновления состояния не прерывают переход. Включены предыдущие исправления клавиатуры операторского бота и интерфейса установки.

Проверены 243 теста Live Viewer; манифест выпуска подписан, самопроверка установщика пройдена. Коммит исходников: ef4bf5dd. Publisher Bot и Private Pool не включены в пользовательский пакет.

## Предыдущий выпуск — 1 декабря 2026 года

**[SuperWorker v0.3.1 — исправления Live Viewer](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-context-recovery-54940df5-20261201-0300)** для Windows x64. Установщик SuperWorker-Setup.exe доступен в разделе Releases.

Исправлено зависание сообщения «Восстанавливаю соединение» после тайм-аута рана при уже восстановленной связи. Возвращены плавные переходы карточек Telegram при привязке устройства и изменении состояния уведомлений. Проверено 242 теста Live Viewer; установщик прошёл проверку целостности.

Исходный коммит: 54940df5. Приватные Publisher и Private Pool в публичный установщик не включены.

## Предыдущий выпуск — 1 декабря 2026 года

**[Скачать актуальный SuperWorker](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-telegram-recovery-ui-654adacb)** для Windows x64. Скачивание через SuperWorker-Setup.exe или команду выше автоматически получает последний опубликованный выпуск.

В этом выпуске исправлена связь с операторским и клиентским Telegram-ботами, обработка отвязки устройства и временных ошибок Telegram. Улучшено переключение Remote MCP между внешним VPN и встроенным Mihomo.

**Графический установщик стал понятнее:** постоянно видимый журнал без технических хешей, понятные сообщения о ходе работы и ошибки, отдельные действия «Установить», «Обновить» и «Восстановить». Контроль целостности и подпись сохранены.

Встроенная версия RunHub: runhub-v0.3.1-telegram-recovery-add4e36e-20261201-0141 (исходники add4e36e). Обновлённый интерфейс установщика: 654adacb. Для уже установленного SuperWorker обновление устанавливается без удаления пользовательских настроек.

## Предыдущий выпуск — 29 ноября 2026 года

**[Актуальный выпуск SuperWorker](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-vpn-failover-d7b9430)**. RunHub: `runhub-v0.3.1-vpn-failover-d7b9430` (исходный коммит `d7b9430`). Исправлены проверка обнаруженного VPN, переключение на подписку/SOCKS5 при недоступности MCP, а также повторная автоматическая авторизация Desktop Commander после сетевого сбоя.

Предыдущий выпуск (исправление пути установки):
**[Исправленный установщик SuperWorker](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-setup-rootfix-1df061d)**. Сборка RunHub: `runhub-v0.3.1-dc-bootstrap-0cd77ae`. Исправлена ошибка установки в каталог непосредственно на другом диске (PowerShell 5.1, родительский путь — корень диска).

- На новом ПК установщик получает зашифрованный набор настроек только после согласования владельца через операторского бота.
- Помимо сети, резервного SOCKS5 и токенов ботов, установщик использует добавленный в Publisher DC-аккаунт для первой авторизации Remote MCP.
- Логин и пароль передаются локальному модельному браузеру через одноразовый защищённый канал. В постоянном профиле хранится OAuth-сеанс, а не исходный пароль.
- Существующий профиль учётной записи не перезаписывается. Сохранены раздельные маршруты MCP и модельного браузера, механизм резервного Mihomo и исправленный ярлык запуска RunHub.

**Ограничения при первом запуске:** тесты установки и авторизации пройдены с имитацией сервера и учётной записи, но полная установка на другом чистом ПК и реальная авторизация на сайте DC ещё не проверены. Если сайт запросит CAPTCHA, подтверждение входа или одноразовый код, потребуется участие человека. Если сайт изменит форму входа, автоматическое заполнение может не сработать и потребуется ручной вход.

Не запускайте одновременно два ПК с одними токенами операторского и уведомляющего Telegram-ботов: поддерживается один активный компьютер.

## Предыдущие версии и откат

Предыдущая публичная версия: [`runhub-v0.3.1-account-shortcut-0069e883`](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-account-shortcut-0069e883). Все выпуски сохранены на [GitHub Releases](https://github.com/Bazovyy/SuperWorker-Release/releases).
