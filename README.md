# SuperWorker — публичная загрузка

Здесь публикуются **готовые установщики SuperWorker для Windows x64**. Исходники разработки и операторский Publisher находятся в отдельных приватных репозиториях.

### Установка одной командой (PowerShell)

```powershell
irm https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1 | iex
```

Команда получает скрипт из этого репозитория. Скрипт скачивает **последний** `SuperWorker-Setup.exe` из GitHub Releases, сверяет SHA-256 со спутным файлом `.sha256` и открывает установщик через стандартный UAC. До запуска можно [прочитать установочный скрипт](install.ps1).

### Прямая загрузка

[SuperWorker-Setup.exe — последняя версия](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe)

[SuperWorker-Setup.exe.sha256 — контрольная сумма](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256)

Контрольную сумму загруженного EXE можно проверить командой `Get-FileHash .\SuperWorker-Setup.exe -Algorithm SHA256`.

**Состав:** пользовательский SuperWorker, операторский Telegram-бот для управления установкой и бот уведомлений; Publisher и Private Pool в публичный установщик **не включены**.

**Примечание:** текущий выпуск проходил проверку целостности встроенных компонентов, сборочные и подготовительные тесты; полный цикл установки и удаления на отдельной чистой Windows остаётся для независимой приёмки. Установка меняет рабочие службы SuperWorker на компьютере пользователя; перед обновлением рекомендуется сохранить конфигурацию.
