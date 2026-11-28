# SuperWorker — установка на Windows x64

Публичный установщик SuperWorker. Здесь находятся загрузочный скрипт и установочные выпуски; приватные компоненты Publisher, Private Pool, ключи и учётные данные сюда не входят.

## Установка

Запусти в PowerShell:

```powershell
irm https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1 | iex
```

Скрипт скачивает **последний выпуск** `SuperWorker-Setup.exe` и `SuperWorker-Setup.exe.sha256`, проверяет SHA-256 и запускает установщик со стандартным подтверждением Windows (UAC).

Прямые ссылки: [установщик](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe) и [контрольная сумма](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Текущий выпуск

**`runhub-v0.3.1-account-shortcut-0069e883`** (29 ноября 2026 года).

- Исправлено создание ярлыка рабочего стола: он активирует штатный RunHub, а не отдельное пустое окно Live Viewer. Старый ярлык `--viewer` обновляется при установке.
- Сохранены механизмы предыдущих сборок: авторизованное подключение Remote MCP, резервирование маршрута MCP через Mihomo при отказе внешнего VPN, отдельный Mihomo для модельного браузера, операторское подтверждение установки и Telegram-уведомления.
- Сборка и целевые тесты исправления пройдены. Контрольные суммы установочного архива и EXE проверены.

**Известное ограничение:** на *чистом ПК* автоматическая OAuth-регистрация DC/Remote MCP ещё не реализована. Подтверждение владельца и автоматическое получение сетевых настроек/токенов Telegram не заменяют авторизацию DC-аккаунта. После установки необходимо проверить действительное подключение Remote MCP.

## Предыдущие выпуски и откат

Предыдущая версия [`runhub-v0.3.1-ui-approval-20261128-r4`](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-ui-approval-20261128-r4) сохранена для отката.

Все версии: [GitHub Releases](https://github.com/Bazovyy/SuperWorker-Release/releases).
