# SuperWorker — установка на Windows x64





Публичный установщик SuperWorker. В этом репозитории нет приватного Publisher, Private Pool, ключей или паролей.





## Установка





В PowerShell:





```powershell


irm https://raw.githubusercontent.com/Bazovyy/SuperWorker-Release/main/install.ps1 | iex


```





Скрипт скачивает [последний установщик](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe) и [контрольную сумму SHA-256](https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download/SuperWorker-Setup.exe.sha256), проверяет файл и запускает его со стандартным запросом Windows UAC.





## Текущий выпуск — 29 ноября 2026 года





**[Актуальный выпуск SuperWorker](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-vpn-failover-d7b9430)**. RunHub: `runhub-v0.3.1-vpn-failover-d7b9430` (исходный коммит `d7b9430`). Исправлены проверка обнаруженного VPN, переключение на подписку/SOCKS5 при недоступности MCP, а также повторная автоматическая авторизация Desktop Commander после сетевого сбоя.

Предыдущий выпуск (исправление установки в выбранную папку):
**[Исправленный установщик SuperWorker](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-setup-rootfix-1df061d)**. Сборка RunHub: `runhub-v0.3.1-dc-bootstrap-0cd77ae`. Исправлена ошибка установки в каталог непосредственно на другом диске (PowerShell 5.1, родительский путь — корень диска).





- На новом ПК установщик получает зашифрованный набор настроек только после согласования владельца через операторского бота.


- Помимо сети, резервного SOCKS5 и токенов ботов, установщик использует добавленный в Publisher DC-аккаунт для первой авторизации Remote MCP.


- Логин и пароль передаются локальному модельному браузеру через одноразовый защищённый канал. В постоянном профиле хранится OAuth-сеанс, а не исходный пароль.


- Существующий профиль учётной записи не перезаписывается. Сохранены раздельные маршруты MCP и модельного браузера, механизм резервного Mihomo и исправленный ярлык запуска RunHub.





**Ограничения при первом запуске:** тесты установки и авторизации пройдены с имитацией сервера и учётной записи, но полная установка на другом чистом ПК и реальная авторизация на сайте DC ещё не проверены. Если сайт запросит CAPTCHA, подтверждение входа или одноразовый код, потребуется участие человека. Если сайт изменит форму входа, автоматическое заполнение может не сработать и потребуется ручной вход.





Не запускайте одновременно два ПК с одними токенами операторского и уведомляющего Telegram-ботов: поддерживается один активный компьютер.





## Предыдущие версии и откат





Предыдущая публичная версия: [`runhub-v0.3.1-account-shortcut-0069e883`](https://github.com/Bazovyy/SuperWorker-Release/releases/tag/runhub-v0.3.1-account-shortcut-0069e883). Все выпуски сохранены на [GitHub Releases](https://github.com/Bazovyy/SuperWorker-Release/releases).
