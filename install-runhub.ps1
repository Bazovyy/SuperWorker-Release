param(
    [Parameter(Mandatory=$false)][string]$Repository = '',
    [Parameter(Mandatory=$true)][string]$Tag,
    [Parameter(Mandatory=$false)][string]$InstallRoot = '',
    [Parameter(Mandatory=$false)][string]$DataRoot = '',
    [Parameter(Mandatory=$false)][string]$LocalArchivePath = '',
    [Parameter(Mandatory=$false)][string]$LocalSha256Path = '',
    [Parameter(Mandatory=$false)][string]$TaskName = 'DesktopCommander-RunHub',
    [Parameter(Mandatory=$false)][string]$UserRunValueName = 'DesktopCommander-RunHub',
    [Parameter(Mandatory=$false)][string]$ServiceName = 'DesktopCommander-SuperWorker',
    [Parameter(Mandatory=$false)][int]$HealthTimeoutSeconds = 35,
    [switch]$PrepareOnly,
    [switch]$KeepRollbackArtifacts,
    [Parameter(Mandatory=$false)][string]$UserBrowserRoot = '',
    [Parameter(Mandatory=$false)][string]$ProductionUserWorkerProbePath = ''
)

$ErrorActionPreference = 'Stop'
if (-not [string]::Equals($env:OS,'Windows_NT',[StringComparison]::OrdinalIgnoreCase)) { throw 'RunHub bootstrap supports Windows only.' }
$nativeArchitecture = if (-not [string]::IsNullOrWhiteSpace($env:PROCESSOR_ARCHITEW6432)) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
if (-not [string]::Equals($nativeArchitecture,'AMD64',[StringComparison]::OrdinalIgnoreCase)) { throw "RunHub bootstrap requires Windows x64 (AMD64); detected '$nativeArchitecture'." }
if ($Tag -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw "Invalid RunHub tag: $Tag" }
if ([string]::IsNullOrWhiteSpace($UserRunValueName)) { throw 'UserRunValueName must not be empty.' }
$UserRunValueName = $UserRunValueName.Trim()
if ([string]::IsNullOrWhiteSpace($ServiceName)) { throw 'ServiceName must not be empty.' }
$ServiceName = $ServiceName.Trim()
$UserRunKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if ([string]::IsNullOrWhiteSpace($InstallRoot)) {
    $programData = [Environment]::GetFolderPath([Environment+SpecialFolder]::CommonApplicationData)
    if ([string]::IsNullOrWhiteSpace($programData)) { throw 'CommonApplicationData is required when InstallRoot is not supplied.' }
    $InstallRoot = Join-Path (Join-Path $programData 'DesktopCommander') 'SuperWorker'
}
$InstallRoot = [IO.Path]::GetFullPath($InstallRoot).TrimEnd('\')
$ProductionRoot = Split-Path -Parent $InstallRoot
if ([string]::IsNullOrWhiteSpace($ProductionRoot)) { throw 'InstallRoot must have a production parent directory.' }
if (-not [string]::IsNullOrWhiteSpace($DataRoot)) { $DataRoot = [IO.Path]::GetFullPath($DataRoot).TrimEnd('\') }
$StableLauncherPath = Join-Path $InstallRoot 'launcher\RunHubLauncher.exe'
$StableLauncherRoot = Split-Path -Parent $StableLauncherPath
$StableLauncherConfigPath = Join-Path $StableLauncherRoot 'launcher.json'
$ServiceBinaryPath = '"{0}" --service' -f $StableLauncherPath
function Install-RunHubDesktopShortcut([string]$LauncherPath,[string]$DesktopPath) {
    if (-not (Test-Path -LiteralPath $LauncherPath -PathType Leaf)) { throw 'SuperWorker desktop launcher is missing.' }
    if ([string]::IsNullOrWhiteSpace($DesktopPath) -or -not (Test-Path -LiteralPath $DesktopPath -PathType Container)) { throw 'Public desktop is unavailable.' }
    $launcherRoot = Split-Path -Parent $LauncherPath
    $startScriptPath = Join-Path $launcherRoot 'Start-SuperWorker.ps1'
    $startCommandPath = Join-Path $launcherRoot 'Start-SuperWorker.cmd'
    $linkPath = Join-Path $DesktopPath 'SuperWorker.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($linkPath)
    if (Test-Path -LiteralPath $linkPath) {
        if ((Get-Item -LiteralPath $linkPath -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Existing desktop shortcut is a reparse point.' }
        $oldLauncher = $link.TargetPath -ieq $LauncherPath -and $link.Arguments -in @('', '--viewer')
        $managedCommand = $link.TargetPath -ieq $startCommandPath -and $link.Arguments -ceq ''
        if (-not ($oldLauncher -or $managedCommand)) { throw 'An unrelated SuperWorker.lnk already exists; it was preserved.' }
    }
    $startScript = @'
param([switch]$StartServiceOnly)
$ErrorActionPreference = 'Stop'
$serviceName = 'DesktopCommander-SuperWorker'
$launcher = Join-Path $PSScriptRoot 'RunHubLauncher.exe'
try {
    if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) { throw 'SuperWorker launcher executable is missing.' }
    $service = Get-Service -Name $serviceName -ErrorAction Stop
    if ($service.Status -ne [ServiceProcess.ServiceControllerStatus]::Running) {
        if ($service.Status -eq [ServiceProcess.ServiceControllerStatus]::Stopped) {
            try {
                Start-Service -Name $serviceName -ErrorAction Stop
            } catch {
                $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
                $principal = New-Object Security.Principal.WindowsPrincipal($identity)
                if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw }
                $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
                $arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $PSCommandPath + '" -StartServiceOnly'
                $admin = Start-Process -FilePath $powershell -ArgumentList $arguments -Verb RunAs -Wait -PassThru -ErrorAction Stop
                if ($admin.ExitCode -ne 0) { throw 'Could not start the SuperWorker service as administrator.' }
            }
        }
        $service = Get-Service -Name $serviceName -ErrorAction Stop
        $service.WaitForStatus([ServiceProcess.ServiceControllerStatus]::Running,[TimeSpan]::FromSeconds(45))
    }
    if ($StartServiceOnly) { exit 0 }
    Start-Process -FilePath $launcher -ArgumentList '--viewer' -ErrorAction Stop
    exit 0
} catch {
    if (-not $StartServiceOnly) {
        Add-Type -AssemblyName System.Windows.Forms
        [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'SuperWorker')
    }
    exit 1
}
'@
    $startCommand = @'
@echo off
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0Start-SuperWorker.ps1"
exit /b %ERRORLEVEL%
'@
    [IO.File]::WriteAllText($startScriptPath, $startScript, [Text.UTF8Encoding]::new($true))
    [IO.File]::WriteAllText($startCommandPath, $startCommand, [Text.Encoding]::ASCII)
    $link.TargetPath = $startCommandPath
    $link.Arguments = ''
    $link.WorkingDirectory = $launcherRoot
    $link.IconLocation = $LauncherPath + ',0'
    $link.Description = 'SuperWorker'
    $link.WindowStyle = 7
    $link.Save()
    $check = $shell.CreateShortcut($linkPath)
    if ($check.TargetPath -ine $startCommandPath -or $check.Arguments -cne '') { throw 'SuperWorker desktop shortcut verification failed.' }
    return $linkPath
}
function Get-RunHubServiceRecord([string]$Name) {
    $escaped = $Name.Replace("'","''")
    return Get-CimInstance Win32_Service -Filter ("Name='{0}'" -f $escaped) -ErrorAction SilentlyContinue
}
function Convert-RunHubServiceStartModeToSc([string]$StartMode) {
    switch ($StartMode) { 'Auto' { return 'auto' }; 'Manual' { return 'demand' }; 'Disabled' { return 'disabled' }; default { return 'auto' } }
}
function Invoke-RunHubServiceControl([string[]]$Arguments) {
    $sc = Join-Path $env:SystemRoot 'System32\sc.exe'
    if (-not (Test-Path -LiteralPath $sc -PathType Leaf)) { throw "sc.exe not found: $sc" }
    & $sc @Arguments | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Service Control Manager rejected '$($Arguments -join ' ')' (exit $LASTEXITCODE)." }
}
function Install-RunHubService([string]$Name,[string]$BinaryPath) {
    $existing = Get-RunHubServiceRecord $Name
    if ($null -ne $existing -and -not [string]::Equals([string]$existing.StartName,'LocalSystem',[StringComparison]::OrdinalIgnoreCase)) { throw "Existing $Name service does not run as LocalSystem." }
    if ($null -ne $existing -and $existing.State -ne 'Stopped') { Stop-Service -Name $Name -Force -ErrorAction Stop }
    if ($null -eq $existing) { Invoke-RunHubServiceControl @('create',$Name,'binPath=',$BinaryPath,'start=','auto','obj=','LocalSystem') }
    else { Invoke-RunHubServiceControl @('config',$Name,'binPath=',$BinaryPath,'start=','auto','obj=','LocalSystem') }
    Set-Service -Name $Name -StartupType Automatic -ErrorAction Stop
}
function Remove-RunHubService([string]$Name) {
    $existing = Get-RunHubServiceRecord $Name
    if ($null -eq $existing) { return }
    if ($existing.State -ne 'Stopped') { Stop-Service -Name $Name -Force -ErrorAction SilentlyContinue }
    Invoke-RunHubServiceControl @('delete',$Name)
    $deadline=(Get-Date).AddSeconds(10)
    do { if ($null -eq (Get-RunHubServiceRecord $Name)) { return }; Start-Sleep -Milliseconds 100 } while ((Get-Date) -lt $deadline)
    throw "Service deletion did not complete: $Name"
}
function Restore-RunHubService([object]$Snapshot,[string]$Name) {
    if ($null -eq $Snapshot) { Remove-RunHubService $Name; return }
    $current = Get-RunHubServiceRecord $Name
    if ($null -ne $current -and $current.State -ne 'Stopped') { Stop-Service -Name $Name -Force -ErrorAction SilentlyContinue }
    $mode=Convert-RunHubServiceStartModeToSc ([string]$Snapshot.StartMode)
    if ($null -eq $current) { Invoke-RunHubServiceControl @('create',$Name,'binPath=',[string]$Snapshot.PathName,'start=',$mode,'obj=','LocalSystem') }
    else { Invoke-RunHubServiceControl @('config',$Name,'binPath=',[string]$Snapshot.PathName,'start=',$mode,'obj=','LocalSystem') }
}

function Get-RunHubProcesses([string]$PackagePath) {
    if ([string]::IsNullOrWhiteSpace($PackagePath)) { return @() }
    $runHubExe = Join-Path $PackagePath 'RunHub.exe'
    $viewerExe = Join-Path $PackagePath 'live-viewer-payload\ChatGPTLive.exe'
    $corePath = Join-Path $PackagePath 'dist\run-hub\index.js'
    return @(Get-CimInstance Win32_Process | Where-Object {
        ($_.Name -eq 'RunHub.exe' -and [string]::Equals([string]$_.ExecutablePath,$runHubExe,[StringComparison]::OrdinalIgnoreCase)) -or
        ($_.Name -eq 'ChatGPTLive.exe' -and [string]::Equals([string]$_.ExecutablePath,$viewerExe,[StringComparison]::OrdinalIgnoreCase)) -or
        ($_.Name -eq 'node.exe' -and ([string]$_.CommandLine).Contains($corePath))
    })
}

function Stop-RunHubProcesses([string]$PackagePath) {
    foreach ($process in @(Get-RunHubProcesses $PackagePath)) { Stop-Process -Id $process.ProcessId -Force -ErrorAction SilentlyContinue }
}

function Wait-RunHubProcessesStopped([string]$PackagePath,[int]$TimeoutSeconds=20) {
    if ([string]::IsNullOrWhiteSpace($PackagePath)) { return $true }
    $deadline=(Get-Date).AddSeconds($TimeoutSeconds)
    do {
        if (@(Get-RunHubProcesses $PackagePath).Count -eq 0) { return $true }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)
    return $false
}

function Test-RunHubProcessHealthy([string]$PackagePath) {
    $runHubExe = Join-Path $PackagePath 'RunHub.exe'
    $corePath = Join-Path $PackagePath 'dist\run-hub\index.js'
    $runhub = @(Get-CimInstance Win32_Process -Filter "Name='RunHub.exe'" | Where-Object {
        [string]::Equals([string]$_.ExecutablePath,$runHubExe,[StringComparison]::OrdinalIgnoreCase)
    })
    $core = @(Get-CimInstance Win32_Process -Filter "Name='node.exe'" | Where-Object { ([string]$_.CommandLine).Contains($corePath) })
    if ($runhub.Count -ne 1 -or $core.Count -ne 1) { return $false }
    return (Test-RunHubCoreHealthRecord (Get-RunHubCoreHealthPath) ([int]$core[0].ProcessId) 10 ([DateTimeOffset]::UtcNow))
}

function Wait-RunHubProcessHealthy([string]$PackagePath,[int]$TimeoutSeconds) {
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    do {
        if (Test-RunHubProcessHealthy $PackagePath) { return $true }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)
    return $false
}

function Get-RunHubCoreHealthPath {
    $runtimeRoot = if ([string]::IsNullOrWhiteSpace($DataRoot)) { $InstallRoot } else { $DataRoot }
    return Join-Path (Join-Path $runtimeRoot 'state') 'core-health.json'
}
function Test-RunHubServiceHealthy([string]$PackagePath,[string]$Name) {
    $service = Get-Service -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $service -or $service.Status -ne 'Running') { return $false }
    $corePath = Join-Path $PackagePath 'dist\run-hub\index.js'
    $core = @(Get-CimInstance Win32_Process -Filter "Name='node.exe'" | Where-Object {
        -not [string]::IsNullOrWhiteSpace([string]$_.CommandLine) -and
        ([string]$_.CommandLine).IndexOf($corePath,[StringComparison]::OrdinalIgnoreCase) -ge 0
    })
    if ($core.Count -ne 1) { return $false }
    return (Test-RunHubCoreHealthRecord (Get-RunHubCoreHealthPath) ([int]$core[0].ProcessId) 10 ([DateTimeOffset]::UtcNow))
}

function Get-RunHubServiceHealthDiagnostic([string]$PackagePath,[string]$Name) {
    $service = Get-Service -Name $Name -ErrorAction SilentlyContinue
    $serviceRecord = Get-CimInstance Win32_Service -Filter ("Name='{0}'" -f $Name) -ErrorAction SilentlyContinue
    $serviceState = if ($null -ne $service) { [string]$service.Status } else { 'missing' }
    $servicePid = if ($null -ne $serviceRecord) { [int]$serviceRecord.ProcessId } else { 0 }
    $servicePath = if ($null -ne $serviceRecord) { [string]$serviceRecord.PathName } else { '' }
    $corePath = Join-Path $PackagePath 'dist\run-hub\index.js'
    $nodeProcesses = @(Get-CimInstance Win32_Process -Filter "Name='node.exe'" -ErrorAction SilentlyContinue | Where-Object {
        -not [string]::IsNullOrWhiteSpace([string]$_.CommandLine) -and
        ([string]$_.CommandLine).IndexOf($corePath,[StringComparison]::OrdinalIgnoreCase) -ge 0
    })
    $packageNodes = @(Get-CimInstance Win32_Process -Filter "Name='node.exe'" -ErrorAction SilentlyContinue | Where-Object {
        -not [string]::IsNullOrWhiteSpace([string]$_.CommandLine) -and
        ([string]$_.CommandLine).IndexOf($PackagePath,[StringComparison]::OrdinalIgnoreCase) -ge 0
    })
    $healthState = 'missing'
    $healthPid = ''
    $remoteConnected = ''
    $heartbeatAge = 'unknown'
    $healthError = ''
    $healthPath = Get-RunHubCoreHealthPath
    if (Test-Path -LiteralPath $healthPath -PathType Leaf) {
        try {
            $health = Get-Content -LiteralPath $healthPath -Raw | ConvertFrom-Json
            $healthState = [string]$health.state
            $healthPid = [string]$health.pid
            $remoteProperty = $health.PSObject.Properties['remoteConnected']
            if ($null -ne $remoteProperty) { $remoteConnected = [string]$remoteProperty.Value }
            $heartbeat = [DateTimeOffset]::Parse([string]$health.heartbeatAt).ToUniversalTime()
            $heartbeatAge = [math]::Round(([DateTimeOffset]::UtcNow - $heartbeat).TotalSeconds,1)
        } catch {
            $healthState = 'invalid'
            $healthError = $_.Exception.Message
        }
    }
    $launcherDetails = 'missing'
    if ($servicePid -gt 0) {
        $launcher = Get-CimInstance Win32_Process -Filter ("ProcessId={0}" -f $servicePid) -ErrorAction SilentlyContinue
        if ($null -ne $launcher) { $launcherDetails = $launcher.Name + '/session=' + $launcher.SessionId + '/path=' + $launcher.ExecutablePath }
    }
    $nodeDetails = ($nodeProcesses | ForEach-Object { 'pid=' + $_.ProcessId + '/session=' + $_.SessionId + '/parent=' + $_.ParentProcessId }) -join ','
    $packageNodeDetails = ($packageNodes | ForEach-Object { 'pid=' + $_.ProcessId + '/session=' + $_.SessionId + '/parent=' + $_.ParentProcessId }) -join ','
    return ('serviceState=' + $serviceState + '; servicePid=' + $servicePid + '; servicePath=' + $servicePath + '; launcher=' + $launcherDetails + '; coreCount=' + $nodeProcesses.Count + ' [' + $nodeDetails + ']; packageNodeCount=' + $packageNodes.Count + ' [' + $packageNodeDetails + ']; healthState=' + $healthState + '; healthPid=' + $healthPid + '; remoteConnected=' + $remoteConnected + '; heartbeatAge=' + $heartbeatAge + '; healthError=' + $healthError)
}

function Wait-RunHubServiceHealthy([string]$PackagePath,[string]$Name,[int]$TimeoutSeconds) {
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    do {
        if (Test-RunHubServiceHealthy $PackagePath $Name) { return $true }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)
    return $false
}

function Get-RunHubConfiguredPipeName([string]$VariableName,[string]$DefaultName) {
    $value = [Environment]::GetEnvironmentVariable($VariableName,[EnvironmentVariableTarget]::Machine)
    if ([string]::IsNullOrWhiteSpace($value)) {
        if ([string]::Equals([string]$env:SUPERWORKER_STAGING_MODE,'1',[StringComparison]::Ordinal)) { throw "Staging mode requires machine pipe variable $VariableName." }
        $value = $DefaultName
    }
    $value = $value.Trim()
    if ($value.Length -gt 200 -or $value -notmatch '^[A-Za-z0-9._-]+$') { throw "Invalid named-pipe value for $VariableName." }
    return $value
}

function Invoke-RunHubPipeJsonRequest([string]$PipeName,[string]$RequestJson,[int]$TimeoutMilliseconds) {
    $client = [System.IO.Pipes.NamedPipeClientStream]::new('.', $PipeName, [System.IO.Pipes.PipeDirection]::InOut, [System.IO.Pipes.PipeOptions]::Asynchronous)
    $reader = $null
    $writer = $null
    try {
        $client.Connect($TimeoutMilliseconds)
        $encoding = [System.Text.UTF8Encoding]::new($false)
        $reader = [System.IO.StreamReader]::new($client,$encoding,$false,1024,$true)
        $writer = [System.IO.StreamWriter]::new($client,$encoding,1024,$true)
        $writer.AutoFlush = $true
        $writer.WriteLine($RequestJson)
        $readTask = $reader.ReadLineAsync()
        if (-not $readTask.Wait($TimeoutMilliseconds)) { throw "Named-pipe response timed out: $PipeName" }
        $responseLine = $readTask.Result
        if ([string]::IsNullOrWhiteSpace($responseLine)) { throw "Named pipe returned an empty response: $PipeName" }
        return ($responseLine | ConvertFrom-Json -ErrorAction Stop)
    } finally {
        if ($null -ne $writer) { $writer.Dispose() }
        if ($null -ne $reader) { $reader.Dispose() }
        $client.Dispose()
    }
}

function Test-RunHubControlSessionPipe([string]$PipeName,[int]$ExpectedSessionId,[string]$PackagePath,[int]$TimeoutMilliseconds) {
    $client = [System.IO.Pipes.NamedPipeClientStream]::new('.', $PipeName, [System.IO.Pipes.PipeDirection]::InOut, [System.IO.Pipes.PipeOptions]::Asynchronous)
    $reader = $null
    $writer = $null
    try {
        $client.Connect($TimeoutMilliseconds)
        $encoding = [System.Text.UTF8Encoding]::new($false)
        $reader = [System.IO.StreamReader]::new($client,$encoding,$false,1024,$true)
        $writer = [System.IO.StreamWriter]::new($client,$encoding,1024,$true)
        $writer.AutoFlush = $true
        $helloTask = $reader.ReadLineAsync()
        if (-not $helloTask.Wait($TimeoutMilliseconds)) { return $false }
        $hello = $helloTask.Result | ConvertFrom-Json -ErrorAction Stop
        if ($hello.type -ne 'hello' -or [int]$hello.protocolVersion -ne 1 -or [int]$hello.pid -le 0) { return $false }
        $requestId = [Guid]::NewGuid().ToString('N')
        $writer.WriteLine('{"id":"' + $requestId + '","operation":"ping","arguments":{}}')
        $responseTask = $reader.ReadLineAsync()
        if (-not $responseTask.Wait($TimeoutMilliseconds)) { return $false }
        $response = $responseTask.Result | ConvertFrom-Json -ErrorAction Stop
        if ($response.id -ne $requestId -or $response.ok -ne $true -or $null -eq $response.result -or $response.result.ready -ne $true -or [int]$response.result.pid -ne [int]$hello.pid) { return $false }
        $controlProcess = Get-CimInstance Win32_Process -Filter ("ProcessId={0}" -f [int]$hello.pid) -ErrorAction SilentlyContinue
        $expectedControlExe = [IO.Path]::GetFullPath((Join-Path $PackagePath 'control-session-payload\RunHubControlSession.exe'))
        if ($null -eq $controlProcess -or [int]$controlProcess.SessionId -ne $ExpectedSessionId -or [string]::IsNullOrWhiteSpace([string]$controlProcess.ExecutablePath) -or -not [string]::Equals([IO.Path]::GetFullPath([string]$controlProcess.ExecutablePath),$expectedControlExe,[StringComparison]::OrdinalIgnoreCase)) { return $false }
        return $true
    } catch {
        return $false
    } finally {
        if ($null -ne $writer) { $writer.Dispose() }
        if ($null -ne $reader) { $reader.Dispose() }
        $client.Dispose()
    }
}

function Test-RunHubSessionShellReady([string]$PackagePath,[int]$SessionId,[string]$ShellPipeName,[string]$ExpectedControlPipeName,[int]$TimeoutMilliseconds) {
    $runHubExe = [IO.Path]::GetFullPath((Join-Path $PackagePath 'RunHub.exe'))
    $shellProcesses = @(Get-CimInstance Win32_Process -Filter "Name='RunHub.exe'" -ErrorAction SilentlyContinue | Where-Object {
        [int]$_.SessionId -eq $SessionId -and
        -not [string]::IsNullOrWhiteSpace([string]$_.ExecutablePath) -and
        [string]::Equals([IO.Path]::GetFullPath([string]$_.ExecutablePath),$runHubExe,[StringComparison]::OrdinalIgnoreCase) -and
        ([string]$_.CommandLine -match '(?i)(?:^|\s)--session-shell(?:\s|$)')
    })
    if ($shellProcesses.Count -ne 1) { return $false }
    $health = Invoke-RunHubPipeJsonRequest $ShellPipeName '{"type":"health"}' $TimeoutMilliseconds
    if ($health.ok -ne $true -or $health.ready -ne $true -or $health.isSessionShell -ne $true) { return $false }
    if ([int]$health.pid -ne [int]$shellProcesses[0].ProcessId -or [int]$health.sessionId -ne $SessionId) { return $false }
    if (-not [string]::Equals([string]$health.shellControlPipeName,$ShellPipeName,[StringComparison]::OrdinalIgnoreCase)) { return $false }
    if (-not [string]::Equals([string]$health.controlSessionPipeName,$ExpectedControlPipeName,[StringComparison]::OrdinalIgnoreCase)) { return $false }
    $ensure = Invoke-RunHubPipeJsonRequest $ShellPipeName '{"type":"ensure_control_session"}' $TimeoutMilliseconds
    if ($ensure.ok -ne $true) { return $false }
    return (Test-RunHubControlSessionPipe $ExpectedControlPipeName $SessionId $PackagePath $TimeoutMilliseconds)
}

function Wait-RunHubSessionShellHealthy([string]$PackagePath,[int]$TimeoutSeconds) {
    $currentProcess = [Diagnostics.Process]::GetCurrentProcess()
    try { $sessionId = $currentProcess.SessionId } finally { $currentProcess.Dispose() }
    if ($sessionId -le 0) { throw 'SessionShell readiness requires an interactive installer session.' }
    $shellPipeName = Get-RunHubConfiguredPipeName 'DESKTOP_COMMANDER_SHELL_CONTROL_PIPE_NAME' 'superworker-shell-control'
    $controlPipeName = Get-RunHubConfiguredPipeName 'DESKTOP_COMMANDER_CONTROL_SESSION_PIPE_NAME' 'DesktopCommanderRunHub.ControlSession'
    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $lastFailure = 'SessionShell process or IPC is not ready.'
    do {
        try {
            if (Test-RunHubSessionShellReady $PackagePath $sessionId $shellPipeName $controlPipeName 750) { return $true }
        } catch {
            $lastFailure = $_.Exception.Message
        }
        Start-Sleep -Milliseconds 250
    } while ((Get-Date) -lt $deadline)
    throw "SessionShell/ControlSession readiness timed out for interactive session ${sessionId}: $lastFailure"
}

function Get-RunHubUserAutostart([string]$Name) {
    if (-not (Test-Path -LiteralPath $UserRunKey -PathType Container)) { return [pscustomobject]@{ Exists=$false; Value='' } }
    $item = Get-ItemProperty -LiteralPath $UserRunKey -Name $Name -ErrorAction SilentlyContinue
    if ($null -eq $item) { return [pscustomobject]@{ Exists=$false; Value='' } }
    $property = $item.PSObject.Properties[$Name]
    if ($null -eq $property) { return [pscustomobject]@{ Exists=$false; Value='' } }
    return [pscustomobject]@{ Exists=$true; Value=[string]$property.Value }
}

function Restore-RunHubUserAutostart([string]$Name,[bool]$Existed,[string]$Value) {
    if ($Existed) {
        New-Item -Path $UserRunKey -Force | Out-Null
        New-ItemProperty -LiteralPath $UserRunKey -Name $Name -Value $Value -PropertyType String -Force | Out-Null
        return
    }
    if (Test-Path -LiteralPath $UserRunKey -PathType Container) { Remove-ItemProperty -LiteralPath $UserRunKey -Name $Name -ErrorAction SilentlyContinue }
}

function New-RunHubPackageProcessStartInfo([string]$PackagePath,[string]$RuntimeDataRoot = '',[string]$RuntimeUserBrowserRoot = '') {
    if ([string]::IsNullOrWhiteSpace($PackagePath)) { throw 'RunHub package path is required.' }
    $package = [IO.Path]::GetFullPath($PackagePath).TrimEnd('\')
    $runHubExe = Join-Path $package 'RunHub.exe'
    if (-not (Test-Path -LiteralPath $runHubExe -PathType Leaf)) { throw "RunHub package is missing RunHub.exe: $runHubExe" }
    $start = New-Object System.Diagnostics.ProcessStartInfo
    $start.FileName = $runHubExe
    $start.Arguments = '--session-shell'
    $start.WorkingDirectory = $package
    $runtimeRoot = Join-Path $package 'dotnet-runtime'
    $runtimeManifest = Join-Path $runtimeRoot 'RUNTIME.json'
    if (Test-Path -LiteralPath $runtimeManifest -PathType Leaf) {
        $dotnetExe = Join-Path $runtimeRoot 'dotnet.exe'
        $runtimeConfig = Join-Path $package 'RunHub.runtimeconfig.json'
        if (-not (Test-Path -LiteralPath $dotnetExe -PathType Leaf)) { throw "RunHub package private runtime is missing dotnet.exe: $dotnetExe" }
        if (-not (Test-Path -LiteralPath $runtimeConfig -PathType Leaf)) { throw "RunHub package is missing RunHub.runtimeconfig.json: $runtimeConfig" }
        $start.UseShellExecute = $false
        $start.EnvironmentVariables['DOTNET_ROOT'] = $runtimeRoot
        $start.EnvironmentVariables['DOTNET_MULTILEVEL_LOOKUP'] = '0'
    } else {
        $start.UseShellExecute = $true
    }
    if (-not [string]::IsNullOrWhiteSpace($RuntimeDataRoot)) {
        $start.UseShellExecute = $false
        $start.EnvironmentVariables['SUPERWORKER_DATA_ROOT'] = [IO.Path]::GetFullPath($RuntimeDataRoot).TrimEnd('\')
    }
    if (-not [string]::IsNullOrWhiteSpace($RuntimeUserBrowserRoot)) {
        $start.UseShellExecute = $false
        $start.EnvironmentVariables['SUPERWORKER_USER_BROWSER_ROOT'] = [IO.Path]::GetFullPath($RuntimeUserBrowserRoot).TrimEnd('\')
    }
    return $start
}

function Start-RunHubPackageProcess([string]$PackagePath,[string]$RuntimeDataRoot = '',[string]$RuntimeUserBrowserRoot = '') {
    $start = New-RunHubPackageProcessStartInfo $PackagePath $RuntimeDataRoot $RuntimeUserBrowserRoot
    $process = [Diagnostics.Process]::Start($start)
    if ($null -eq $process) { throw "RunHub package process did not start: $PackagePath" }
    return $process
}
function Get-RunHubPackageFromRunValue([string]$Value) {
    if ([string]::IsNullOrWhiteSpace($Value)) { return '' }
    $match = [regex]::Match($Value.Trim(),'^(?:"(?<exe>[^"]+)"|(?<exe>\S+))')
    if (-not $match.Success) { return '' }
    $exe = $match.Groups['exe'].Value
    if (-not [string]::Equals([IO.Path]::GetFileName($exe),'RunHub.exe',[StringComparison]::OrdinalIgnoreCase)) { return '' }
    try { return [IO.Path]::GetFullPath((Split-Path -Parent $exe)).TrimEnd('\') } catch { return '' }
}

function Write-RunHubLauncherConfig([string]$InstallRootPath,[string]$RuntimeDataRoot,[string]$RuntimeUserBrowserRoot) {
    New-Item -ItemType Directory -Path $StableLauncherRoot -Force | Out-Null
    $payload = [ordered]@{
        schemaVersion = 1
        installRoot = [IO.Path]::GetFullPath($InstallRootPath).TrimEnd('\')
        dataRoot = if ([string]::IsNullOrWhiteSpace($RuntimeDataRoot)) { $null } else { [IO.Path]::GetFullPath($RuntimeDataRoot).TrimEnd('\') }
        userBrowserRoot = [IO.Path]::GetFullPath($RuntimeUserBrowserRoot).TrimEnd('\')
    } | ConvertTo-Json -Compress
    $temp = $StableLauncherConfigPath + '.tmp-' + [Guid]::NewGuid().ToString('N')
    [IO.File]::WriteAllText($temp,$payload,[Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $temp -Destination $StableLauncherConfigPath -Force
}

function Install-RunHubStableLauncher([string]$CandidatePath) {
    $source = Join-Path $CandidatePath 'launcher-payload\RunHubLauncher.exe'
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "RunHubLauncher payload missing: $source" }
    $hadPrevious = Test-Path -LiteralPath $StableLauncherPath -PathType Leaf
    if ($hadPrevious) {
        $sourceHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
        $existingHash = (Get-FileHash -LiteralPath $StableLauncherPath -Algorithm SHA256).Hash
        if ([string]::Equals($sourceHash,$existingHash,[StringComparison]::OrdinalIgnoreCase)) {
            return [pscustomobject]@{ HadPrevious=$true; BackupPath=''; ReusedExisting=$true }
        }
    }
    New-Item -ItemType Directory -Path $StableLauncherRoot -Force | Out-Null
    $temp = Join-Path $StableLauncherRoot ('RunHubLauncher.exe.tmp-' + [Guid]::NewGuid().ToString('N'))
    $backup = Join-Path $StableLauncherRoot ('RunHubLauncher.exe.bak-' + [Guid]::NewGuid().ToString('N'))
    Copy-Item -LiteralPath $source -Destination $temp
    try {
        if ($hadPrevious) { [IO.File]::Replace($temp,$StableLauncherPath,$backup) }
        else { [IO.File]::Move($temp,$StableLauncherPath) }
        return [pscustomobject]@{ HadPrevious=$hadPrevious; BackupPath=if($hadPrevious){$backup}else{''}; ReusedExisting=$false }
    } catch {
        if (Test-Path -LiteralPath $temp -PathType Leaf) { Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue }
        throw
    }
}

function Restore-RunHubStableLauncher([object]$Snapshot) {
    if ($null -eq $Snapshot -or $Snapshot.ReusedExisting) { return }
    if ($Snapshot.HadPrevious -and (Test-Path -LiteralPath $Snapshot.BackupPath -PathType Leaf)) {
        if (Test-Path -LiteralPath $StableLauncherPath -PathType Leaf) { Remove-Item -LiteralPath $StableLauncherPath -Force }
        Move-Item -LiteralPath $Snapshot.BackupPath -Destination $StableLauncherPath
    } elseif (-not $Snapshot.HadPrevious -and (Test-Path -LiteralPath $StableLauncherPath -PathType Leaf)) {
        Remove-Item -LiteralPath $StableLauncherPath -Force
    }
}

function Remove-RunHubFirstInstallLauncher([object]$Snapshot,[string]$LauncherPath) {
    # A byte-identical launcher was deliberately reused; it is not a candidate artifact.
    if ($null -eq $Snapshot -or [bool]$Snapshot.ReusedExisting) { return }
    if (Test-Path -LiteralPath $LauncherPath -PathType Leaf) {
        Remove-Item -LiteralPath $LauncherPath -Force -ErrorAction Stop
    }
    $backupPath = [string]$Snapshot.BackupPath
    if (-not [string]::IsNullOrWhiteSpace($backupPath) -and (Test-Path -LiteralPath $backupPath -PathType Leaf)) {
        Remove-Item -LiteralPath $backupPath -Force -ErrorAction Stop
    }
}
function Complete-RunHubStableLauncher([object]$Snapshot) {
    if ($null -ne $Snapshot -and -not $Snapshot.ReusedExisting -and $Snapshot.HadPrevious -and (Test-Path -LiteralPath $Snapshot.BackupPath -PathType Leaf)) {
        Remove-Item -LiteralPath $Snapshot.BackupPath -Force -ErrorAction SilentlyContinue
    }
}

$tempRoot = ''
$corePath = Join-Path $PSScriptRoot 'run-hub-install-core.ps1'
try {
    if (-not (Test-Path -LiteralPath $corePath -PathType Leaf)) {
        if ([string]::IsNullOrWhiteSpace($Repository)) { throw 'Repository is required to download run-hub-install-core.ps1.' }
        $tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('DesktopCommanderRunHub-bootstrap-' + [Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
        $corePath = Join-Path $tempRoot 'run-hub-install-core.ps1'
        $coreUri = "https://raw.githubusercontent.com/$Repository/$Tag/scripts/run-hub-install-core.ps1"
        Invoke-WebRequest -UseBasicParsing -Uri $coreUri -OutFile $corePath
    }
    . $corePath
    $UserBrowserRoot = Resolve-RunHubUserBrowserRoot $ProductionRoot $UserBrowserRoot

    $archivePath = $LocalArchivePath
    $hashPath = $LocalSha256Path
    $hasLocalArchive = -not [string]::IsNullOrWhiteSpace($archivePath)
    $hasLocalHash = -not [string]::IsNullOrWhiteSpace($hashPath)
    if ($hasLocalArchive -ne $hasLocalHash) { throw 'LocalArchivePath and LocalSha256Path must be supplied together.' }
    if (-not $hasLocalArchive) {
        if ([string]::IsNullOrWhiteSpace($Repository)) { throw 'Repository is required when local release assets are not supplied.' }
        if ([string]::IsNullOrWhiteSpace($tempRoot)) {
            $tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('DesktopCommanderRunHub-bootstrap-' + [Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
        }
        $archiveName = "$Tag-win-x64.zip"
        $archivePath = Join-Path $tempRoot $archiveName
        $hashPath = "$archivePath.sha256"
        $assetBase = "https://github.com/$Repository/releases/download/$Tag"
        Invoke-WebRequest -UseBasicParsing -Uri "$assetBase/$archiveName" -OutFile $archivePath
        Invoke-WebRequest -UseBasicParsing -Uri "$assetBase/$archiveName.sha256" -OutFile $hashPath
    }

    $prepared = Install-RunHubReleaseFiles $archivePath $hashPath $InstallRoot $Tag
    Write-Output "VersionPath: $($prepared.VersionPath)"
    Write-Output "Sha256: $($prepared.Sha256)"
    Write-Output "SourceCommit: $($prepared.SourceCommit)"
    Write-Output ("AlreadyInstalled: " + $prepared.AlreadyInstalled.ToString().ToLowerInvariant())
    if ($PrepareOnly) { Write-Output 'PrepareOnly: activation unchanged'; return }

    $candidatePath = $prepared.VersionPath
    $candidateExe = Join-Path $candidatePath 'RunHub.exe'
    $candidatePointer = [pscustomobject]@{ versionPath=$candidatePath; sha256=$prepared.Sha256; sourceCommit=$prepared.SourceCommit }
    $PreviousPointer = Read-RunHubPointer $InstallRoot 'current'
    $PreviousRollbackPointer = Read-RunHubPointer $InstallRoot 'previous'
    $PreviousService = Get-RunHubServiceRecord $ServiceName
    if ($null -ne $PreviousService -and -not [string]::Equals([string]$PreviousService.StartName,'LocalSystem',[StringComparison]::OrdinalIgnoreCase)) { throw "Existing $ServiceName service does not run as LocalSystem." }
    $PreviousServiceWasRunning = ($null -ne $PreviousService -and $PreviousService.State -eq 'Running')
    $PreviousTask = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    $UseScheduledTask = ($null -ne $PreviousTask)
    $PreviousTaskXml = if ($UseScheduledTask) { [string](Export-ScheduledTask -TaskName $TaskName) } else { '' }
    $PreviousTaskWasRunning = ($UseScheduledTask -and $PreviousTask.State -eq 'Running')
    $runSnapshot = Get-RunHubUserAutostart $UserRunValueName
    $PreviousRunValueExists = [bool]$runSnapshot.Exists
    $PreviousRunValue = [string]$runSnapshot.Value
    $PreviousPackagePath = if ($null -ne $PreviousPointer) { [string]$PreviousPointer.versionPath } else { '' }
    if ($UseScheduledTask -and [string]::IsNullOrWhiteSpace($PreviousPackagePath)) {
        foreach ($action in $PreviousTask.Actions) {
            if (-not [string]::IsNullOrWhiteSpace($action.Execute) -and [IO.Path]::GetFileName([string]$action.Execute) -eq 'RunHub.exe') { $PreviousPackagePath = [IO.Path]::GetFullPath((Split-Path -Parent $action.Execute)).TrimEnd('\'); break }
        }
    }
    $PreviousRunPackagePath = if ([string]::IsNullOrWhiteSpace($PreviousPackagePath)) { Get-RunHubPackageFromRunValue $PreviousRunValue } else { $PreviousPackagePath }
    if ($UseScheduledTask -and -not $PreviousTaskWasRunning -and -not [string]::IsNullOrWhiteSpace($PreviousPackagePath)) { $PreviousTaskWasRunning = (@(Get-RunHubProcesses $PreviousPackagePath).Count -gt 0) }

    $NetworkServiceName = 'DesktopCommander-NetworkTransport'
    $PreviousNetworkService = Get-CimInstance Win32_Service -Filter "Name='DesktopCommander-NetworkTransport'" -ErrorAction SilentlyContinue
    if ($null -ne $PreviousNetworkService -and $PreviousNetworkService.StartName -ne 'LocalSystem') {
        throw 'Existing NetworkTransport service is not owned by LocalSystem; preserving unrelated service.'
    }
    $PreviousNetworkServiceWasRunning = ($null -ne $PreviousNetworkService -and $PreviousNetworkService.State -eq 'Running')
    $FirstInstallation = ($null -eq $PreviousPointer -and $null -eq $PreviousService -and -not $UseScheduledTask -and -not $PreviousRunValueExists)
    $NetworkServiceChanged = $false
    $launcherSnapshot = $null
    $userBrowserSnapshot = $null
    $launcherConfigExisted = Test-Path -LiteralPath $StableLauncherConfigPath -PathType Leaf
    $launcherConfigPreviousContent = if ($launcherConfigExisted) { [IO.File]::ReadAllText($StableLauncherConfigPath) } else { '' }
    $launcherConfigWritten = $false
    $pointerPromoted = $false
    $RuntimeIdentity = 'S-1-5-18'
    Ensure-RunHubRuntimeStateAcl $InstallRoot $RuntimeIdentity
    Ensure-RunHubRuntimeStateAcl $UserBrowserRoot $RuntimeIdentity

    try {
        if ($PreviousServiceWasRunning) { Stop-Service -Name $ServiceName -Force -ErrorAction Stop }
        if ($UseScheduledTask) { Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue }
        $stoppedPackages=@()
        if (-not [string]::IsNullOrWhiteSpace($PreviousPackagePath)) {
            Stop-RunHubProcesses $PreviousPackagePath
            $stoppedPackages += $PreviousPackagePath
        }
        if (-not [string]::IsNullOrWhiteSpace($PreviousRunPackagePath) -and -not [string]::Equals($PreviousRunPackagePath,$PreviousPackagePath,[StringComparison]::OrdinalIgnoreCase)) {
            Stop-RunHubProcesses $PreviousRunPackagePath
            $stoppedPackages += $PreviousRunPackagePath
        }
        foreach($stoppedPath in $stoppedPackages) {
            if (-not (Wait-RunHubProcessesStopped $stoppedPath 20)) {
                $left=@(Get-RunHubProcesses $stoppedPath)
                $details=($left | ForEach-Object { 'pid='+$_.ProcessId+'/session='+$_.SessionId+'/path='+$_.ExecutablePath }) -join ','
                throw ('PREVIOUS_PACKAGE_PROCESSES_DID_NOT_EXIT path='+$stoppedPath+' remaining='+$details)
            }
        }
        $unexpectedRunHubs=@(Get-CimInstance Win32_Process -Filter "Name='RunHub.exe'")
        if($unexpectedRunHubs.Count -gt 0) {
            $details=($unexpectedRunHubs | ForEach-Object { 'pid='+$_.ProcessId+'/session='+$_.SessionId+'/path='+$_.ExecutablePath }) -join ','
            throw ('UNEXPECTED_RUNHUB_INSTANCE_BEFORE_CANDIDATE_START '+$details)
        }

        $userBrowserSnapshot = Install-RunHubUserBrowserPayload -PackagePath $candidatePath -ProductionRoot $ProductionRoot -ExpectedPackageSha256 $prepared.Sha256 -SupportedProtocolMin 1 -SupportedProtocolMax 1 -UserBrowserRootOverride $UserBrowserRoot
        $networkPayload = Join-Path $candidatePath 'network-transport-payload'
        $networkInstaller = Join-Path $networkPayload 'install-network-transport.ps1'
        $networkExe = Join-Path $networkPayload 'NetworkTransport.exe'
        $networkMihomo = Join-Path $networkPayload 'mihomo.exe'
        foreach ($p in @($networkInstaller,$networkExe,$networkMihomo)) {
            if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw "Required NetworkTransport component is missing: $p" }
        }
        $NetworkServiceChanged = $true
        & $networkInstaller -ServicePath $networkExe -MihomoPath $networkMihomo -RunHubRoot $InstallRoot -RecoveryRoot (Join-Path $ProductionRoot 'Recovery') -ServiceName $NetworkServiceName
        if ($LASTEXITCODE -ne 0) { throw "NetworkTransport service installation failed: $LASTEXITCODE" }
        $newNetworkService = Get-Service -Name $NetworkServiceName -ErrorAction Stop
        if ($newNetworkService.Status -ne 'Running') { throw 'NetworkTransport service did not reach Running.' }
        $candidateProcess = Start-RunHubPackageProcess $candidatePath $DataRoot $UserBrowserRoot
        try {
            $null = Wait-RunHubSessionShellHealthy $candidatePath $HealthTimeoutSeconds
        } catch {
            $candidateProcess.Refresh()
            $candidateExited=$candidateProcess.HasExited
            $candidateExitCode=if($candidateExited){$candidateProcess.ExitCode}else{'still-running'}
            throw ('new RunHub candidate failed SessionShell/ControlSession readiness; launchPid='+$candidateProcess.Id+'; exited='+$candidateExited+'; exitCode='+$candidateExitCode+'; '+$_.Exception.Message)
        }

        $launcherSnapshot = Install-RunHubStableLauncher $candidatePath
        Write-RunHubLauncherConfig $InstallRoot $DataRoot $UserBrowserRoot
        $launcherConfigWritten = $true
        $null = Promote-RunHubPointer $InstallRoot $candidatePointer
        $pointerPromoted = $true

        Install-RunHubService $ServiceName $ServiceBinaryPath
        Stop-RunHubProcesses $candidatePath
        if (-not (Wait-RunHubProcessesStopped $candidatePath 20)) { throw 'CANDIDATE_PROCESSES_DID_NOT_EXIT_BEFORE_SERVICE_START' }
        Start-Service -Name $ServiceName -ErrorAction Stop
        if (-not (Wait-RunHubServiceHealthy $candidatePath $ServiceName $HealthTimeoutSeconds)) {
            $serviceHealthDiagnostic = ''
            try {
                $serviceHealthDiagnostic = Get-RunHubServiceHealthDiagnostic $candidatePath $ServiceName
            } catch {
                $serviceHealthDiagnostic = 'diagnostic-error=' + $_.Exception.Message
            }
            throw ('RunHub stable launcher Windows service health check failed; RUNHUB_SERVICE_HEALTH_DIAGNOSTIC ' + $serviceHealthDiagnostic)
        }
        if (-not (Wait-RunHubSessionShellHealthy $candidatePath $HealthTimeoutSeconds)) { throw 'RunHub SessionShell/ControlSession IPC readiness check failed for the current interactive session' }
        # Keep the old launcher and pointer rollback available until the REAL
        # ordinary user worker has registered and the remote device has returned.
        if (-not [string]::IsNullOrWhiteSpace($ProductionUserWorkerProbePath)) {
            $probeFile=[IO.Path]::GetFullPath($ProductionUserWorkerProbePath)
            $node=Join-Path $candidatePath 'node.exe'
            if (-not (Test-Path -LiteralPath $probeFile -PathType Leaf) -or -not (Test-Path -LiteralPath $node -PathType Leaf)) {
                throw 'Production user-worker probe or bundled Node executable is missing'
            }
            $savedErrorAction=$ErrorActionPreference
            try {
                $ErrorActionPreference='Continue'
                & $node $probeFile
                $probeCode=$LASTEXITCODE
            } finally { $ErrorActionPreference=$savedErrorAction }
            if ($probeCode -ne 0) { throw "Production user worker or remote connection readiness failed (exit $probeCode)" }
        }

        if ($UseScheduledTask) { Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction Stop }
        if (Test-Path -LiteralPath $UserRunKey -PathType Container) { Remove-ItemProperty -LiteralPath $UserRunKey -Name $UserRunValueName -ErrorAction SilentlyContinue }
        $activationMode = 'windows-service-launcher'

        if ($KeepRollbackArtifacts) {
            Write-Output 'RollbackArtifacts: retained'
            if ($null -ne $launcherSnapshot -and -not [string]::IsNullOrWhiteSpace([string]$launcherSnapshot.BackupPath)) {
                Write-Output ("RetainedLauncherBackup: " + [string]$launcherSnapshot.BackupPath)
            }
        } else {
            Complete-RunHubStableLauncher $launcherSnapshot
            Complete-RunHubUserBrowserPayload $userBrowserSnapshot
            $userBrowserSnapshot = $null
        }
        Write-Output "ActivationMode: $activationMode"
        Write-Output "StableLauncher: $StableLauncherPath"
        Write-Output 'Health: PASS'
        Write-Output "Current: $candidatePath"
        if ($ServiceName -ceq 'DesktopCommander-SuperWorker') {
            try {
                $shortcut = Install-RunHubDesktopShortcut $StableLauncherPath ([Environment]::GetFolderPath('CommonDesktopDirectory'))
                Write-Output "DesktopShortcut: $shortcut"
            } catch { Write-Warning ("Desktop shortcut not created: " + $_.Exception.Message) }
        }
    } catch {
        $activationFailure = $_.Exception.Message
        # Stop the service before changing its in-use launcher executable.
        try {
            $serviceAtRollback = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
            if ($null -ne $serviceAtRollback -and $serviceAtRollback.Status -ne 'Stopped') {
                Stop-Service -Name $ServiceName -Force -ErrorAction Stop
                $serviceAtRollback.WaitForStatus([ServiceProcess.ServiceControllerStatus]::Stopped,[TimeSpan]::FromSeconds(25))
            }
        } catch { $activationFailure += '; service stop before rollback failed: ' + $_.Exception.Message }
        try {
            Stop-RunHubProcesses $candidatePath
            if (-not (Wait-RunHubProcessesStopped $candidatePath 20)) { throw 'CANDIDATE_PROCESSES_DID_NOT_EXIT_DURING_ROLLBACK' }
        }
        catch { $activationFailure += '; candidate stop failed: ' + $_.Exception.Message }

        if ($null -ne $userBrowserSnapshot) {
            try {
                Restore-RunHubUserBrowserPayload -Snapshot $userBrowserSnapshot
                $userBrowserSnapshot = $null
            } catch { $activationFailure += '; user browser rollback failed: ' + $_.Exception.Message }
        }

        if ($launcherConfigWritten) {
            try {
                if ($launcherConfigExisted) {
                    $restoreConfigTemp = $StableLauncherConfigPath + '.rollback-' + [Guid]::NewGuid().ToString('N')
                    [IO.File]::WriteAllText($restoreConfigTemp,$launcherConfigPreviousContent,[Text.UTF8Encoding]::new($false))
                    Move-Item -LiteralPath $restoreConfigTemp -Destination $StableLauncherConfigPath -Force
                } elseif (Test-Path -LiteralPath $StableLauncherConfigPath -PathType Leaf) {
                    Remove-Item -LiteralPath $StableLauncherConfigPath -Force
                }
                $launcherConfigWritten = $false
            } catch { $activationFailure += '; launcher config rollback failed: ' + $_.Exception.Message }
        }

        if ($pointerPromoted) {
            try {
                Restore-RunHubPointer $InstallRoot $PreviousPointer
                if ($null -ne $PreviousRollbackPointer) {
                    Write-RunHubPointer $InstallRoot 'previous' $PreviousRollbackPointer
                } else {
                    $previousPath = Join-Path $InstallRoot 'previous.json'
                    if (Test-Path -LiteralPath $previousPath -PathType Leaf) { Remove-Item -LiteralPath $previousPath -Force }
                }
            } catch { $activationFailure += '; pointer rollback failed: ' + $_.Exception.Message }
        }
        if ($FirstInstallation) {
            # Remove only a launcher created for this candidate; preserve a byte-identical reused launcher.
            try { Remove-RunHubFirstInstallLauncher $launcherSnapshot $StableLauncherPath }
            catch { $activationFailure += '; fresh-install launcher cleanup failed: ' + $_.Exception.Message }
        } else {
            try { Restore-RunHubStableLauncher $launcherSnapshot }
            catch { $activationFailure += '; stable launcher rollback failed: ' + $_.Exception.Message }
        }

        if ($NetworkServiceChanged) {
            try {
                $networkNow = Get-Service -Name $NetworkServiceName -ErrorAction SilentlyContinue
                if ($null -ne $networkNow -and $networkNow.Status -ne 'Stopped') {
                    Stop-Service -Name $NetworkServiceName -Force -ErrorAction Stop
                }
                if ($null -eq $PreviousNetworkService) {
                    & sc.exe delete $NetworkServiceName | Out-Null
                    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne 1060) { throw "NetworkTransport service delete failed: $LASTEXITCODE" }
                } else {
                    $previousNetworkStartMode = Convert-RunHubServiceStartModeToSc ([string]$PreviousNetworkService.StartMode)
                    & sc.exe config $NetworkServiceName 'binPath=' ([string]$PreviousNetworkService.PathName) 'start=' $previousNetworkStartMode 'obj=' 'LocalSystem' | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw "Previous NetworkTransport service restoration failed: $LASTEXITCODE" }
                    if ($PreviousNetworkServiceWasRunning) {
                        Start-Service -Name $NetworkServiceName -ErrorAction Stop
                    }
                }
            } catch { $activationFailure += '; NetworkTransport rollback failed: ' + $_.Exception.Message }
        }
        try { Restore-RunHubService $PreviousService $ServiceName }
        catch { $activationFailure += '; service rollback failed: ' + $_.Exception.Message }
        if (-not [string]::IsNullOrWhiteSpace($PreviousTaskXml)) {
            try { Register-ScheduledTask -TaskName $TaskName -Xml $PreviousTaskXml -Force -ErrorAction Stop | Out-Null }
            catch { $activationFailure += '; previous task restore failed: ' + $_.Exception.Message }
        }
        try { Restore-RunHubUserAutostart $UserRunValueName $PreviousRunValueExists $PreviousRunValue }
        catch { $activationFailure += '; user autostart rollback failed: ' + $_.Exception.Message }

        if ($null -ne $PreviousService -and $PreviousServiceWasRunning) {
            try {
                Start-Service -Name $ServiceName -ErrorAction Stop
                if (-not [string]::IsNullOrWhiteSpace($PreviousPackagePath) -and -not (Wait-RunHubServiceHealthy $PreviousPackagePath $ServiceName $HealthTimeoutSeconds)) { throw 'previous RunHub service failed health check after rollback' }
            } catch { $activationFailure += '; previous RunHub service restart failed: ' + $_.Exception.Message }
        } elseif ($UseScheduledTask -and $PreviousTaskWasRunning) {
            try {
                Start-ScheduledTask -TaskName $TaskName -ErrorAction Stop
                if (-not [string]::IsNullOrWhiteSpace($PreviousPackagePath) -and -not (Wait-RunHubProcessHealthy $PreviousPackagePath $HealthTimeoutSeconds)) { throw 'previous RunHub task failed health check after rollback' }
            } catch { $activationFailure += '; previous RunHub task restart failed: ' + $_.Exception.Message }
        } elseif ($PreviousRunValueExists -and -not [string]::IsNullOrWhiteSpace($PreviousRunPackagePath)) {
            try {
                $previousExe = Join-Path $PreviousRunPackagePath 'RunHub.exe'
                if (Test-Path -LiteralPath $previousExe -PathType Leaf) {
                    $null = Start-RunHubPackageProcess $PreviousRunPackagePath $DataRoot $UserBrowserRoot
                    if (-not (Wait-RunHubProcessHealthy $PreviousRunPackagePath $HealthTimeoutSeconds)) { throw 'previous RunHub package failed health check after rollback' }
                }
            } catch { $activationFailure += '; previous RunHub user-autostart restart failed: ' + $_.Exception.Message }
        }
        throw "RunHub activation failed: $activationFailure"
    }
} finally {
    if (-not [string]::IsNullOrWhiteSpace($tempRoot) -and (Test-Path -LiteralPath $tempRoot)) { Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue }
}
