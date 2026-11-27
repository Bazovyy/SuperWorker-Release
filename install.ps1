[CmdletBinding()]
param(
    [switch]$DownloadOnly
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# Public distribution endpoint; no credentials or private configuration are required.
$releaseBase = 'https://github.com/Bazovyy/SuperWorker-Release/releases/latest/download'
$folder = Join-Path ([IO.Path]::GetTempPath()) ('SuperWorker-Setup-' + [Guid]::NewGuid().ToString('N'))
$setup = Join-Path $folder 'SuperWorker-Setup.exe'
$checksumFile = Join-Path $folder 'SuperWorker-Setup.exe.sha256'

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    [void](New-Item -ItemType Directory -Path $folder -ErrorAction Stop)
    Write-Host 'Скачивание SuperWorker с GitHub...'
    Invoke-WebRequest -UseBasicParsing -Uri ($releaseBase + '/SuperWorker-Setup.exe.sha256') -OutFile $checksumFile -ErrorAction Stop
    $checksumText = [IO.File]::ReadAllText($checksumFile).Trim()
    $match = [regex]::Match($checksumText, '^(?<sha>[a-fA-F0-9]{64})[ \t]+\*?SuperWorker-Setup\.exe$')
    if (-not $match.Success) { throw 'Неверный формат контрольной суммы выпуска.' }

    Invoke-WebRequest -UseBasicParsing -Uri ($releaseBase + '/SuperWorker-Setup.exe') -OutFile $setup -ErrorAction Stop
    if ((Get-Item -LiteralPath $setup).Length -lt 1MB) { throw 'Скачан неполный установщик.' }
    $actual = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash
    if ($actual -ine $match.Groups['sha'].Value) { throw 'Контрольная сумма установщика не совпала. Запуск отменён.' }
    Write-Host ('Проверка SHA-256 пройдена: ' + $actual)

    if ($DownloadOnly) {
        Write-Host ('Установщик сохранён: ' + $setup)
        return
    }

    Write-Host 'Открываю мастер установки SuperWorker...'
    $process = Start-Process -FilePath $setup -Verb RunAs -PassThru -Wait -ErrorAction Stop
    if ($process.ExitCode -ne 0) { throw ('Установщик завершился с кодом ' + $process.ExitCode) }
    Write-Host 'Мастер установки закрыт. Статус установки смотри в его окне.'
}
catch {
    Write-Error ('SuperWorker: ' + $_.Exception.Message)
    throw
}
