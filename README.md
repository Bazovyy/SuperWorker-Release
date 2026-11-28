# SuperWorker — установка на Windows x64

Публичный установщик SuperWorker. Здесь размещён только загрузчик; готовая программа распространяется через [GitHub Releases](https://github.com/Bazovyy/SuperWorker-Release/releases/latest).

## Быстрая установка

Запусти в PowerShell:

```powershell
irm https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1 | iex
```

Загрузчик получает последнюю версию `SuperWorker-Setup.exe` и отдельный файл `SuperWorker-Setup.exe.sha256`, проверяет SHA-256 скачанного файла **перед запуском** и запрашивает стандартное подтверждение Windows (UAC).

Можно скачать напрямую: [SuperWorker-Setup.exe](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe) · [SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256).

## Подтверждение новой установки

Если необходимые приватные настройки ещё не присутствуют на компьютере, установщик отправляет запрос владельцу через существующего операторского Telegram-бота. Владелец подтверждает или отклоняет заявку; **устанавливающему пользователю Telegram не нужен**. Без подтверждения установка не начинается. После разрешения установщик однократно получает данные для доступа к защищённым релеям и через них извлекает конфигурацию Telegram, VPN и резервного SOCKS5, если она доступна в приватном хранилище.

Операторские токены, ключ приватного хранилища, Publisher и Private Pool **не включены** в публичный EXE или репозиторий. Publisher и Private Pool остаются инструментами владельца.

## Проверки и ограничения

Для актуального выпуска проверены отправка Telegram-карточки, подтверждение владельцем, одноразовая выдача разрешения Cloudflare, получение конфигурации, проверка релеев, SHA-256 и изолированная распаковка пакета RunHub. Полноценная установка на чистой Windows отдельно **не проверялась**.

Последний выпуск обновляет установщик и сохраняет встроенный пакет RunHub `runhub-v0.3.1-network-helper-20261128-r3`. [Предыдущий выпуск](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-network-helper-20261128-r3) доступен для отката.
