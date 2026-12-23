Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
function Get-Sha256Hex([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    try {
        $sha = [Security.Cryptography.SHA256]::Create()
        try {
            return ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-','').ToLowerInvariant()
        } finally {
            $sha.Dispose()
        }
    } finally {
        $stream.Dispose()
    }
}

function Get-RunHubUserBrowserExtensionId([string]$ManifestPath) {
    try { $manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json }
    catch { throw "Invalid user browser extension manifest: $ManifestPath" }
    $key = [string]$manifest.key
    if ([string]::IsNullOrWhiteSpace($key)) { throw 'User browser extension manifest key is required.' }
    try { $publicKey = [Convert]::FromBase64String($key) }
    catch { throw 'User browser extension manifest key is not valid base64.' }
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $hash = $sha.ComputeHash($publicKey) } finally { $sha.Dispose() }
    $alphabet = 'abcdefghijklmnop'
    $builder = [Text.StringBuilder]::new(32)
    for ($i = 0; $i -lt 16; $i++) {
        $null = $builder.Append($alphabet[[int](($hash[$i] -shr 4) -band 0x0f)])
        $null = $builder.Append($alphabet[[int]($hash[$i] -band 0x0f)])
    }
    return $builder.ToString()
}

function Assert-RunHubUserBrowserPayload([string]$PackagePath) {
    $payloadRoot = Join-Path $PackagePath 'user-browser-payload'
    $runtimePath = Join-Path $payloadRoot 'USER_BROWSER_RUNTIME.json'
    $sourceCommitPath = Join-Path $PackagePath 'SOURCE_COMMIT.txt'
    $extensionIdPath = Join-Path $payloadRoot 'extension\chromium\EXTENSION_ID.txt'
    $extensionManifestPath = Join-Path $payloadRoot 'extension\chromium\manifest.json'
    $requiredPayloadFiles = @(
        $runtimePath,
        $sourceCommitPath,
        $extensionIdPath,
        $extensionManifestPath,
        (Join-Path $payloadRoot 'host\UserBrowserNativeHost.exe'),
        (Join-Path $payloadRoot 'host\UserBrowserNativeHost.dll'),
        (Join-Path $payloadRoot 'host\UserBrowserNativeHost.deps.json'),
        (Join-Path $payloadRoot 'host\UserBrowserNativeHost.runtimeconfig.json'),
        (Join-Path $payloadRoot 'extension\chromium\protocol.js'),
        (Join-Path $payloadRoot 'extension\chromium\service-worker.js'),
        (Join-Path $payloadRoot 'extension\chromium\page-agent.js'),
        (Join-Path $payloadRoot 'install-user-browser.ps1')
    )
    foreach ($path in $requiredPayloadFiles) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required user browser package member missing: $path" }
    }
    try { $runtime = Get-Content -LiteralPath $runtimePath -Raw | ConvertFrom-Json }
    catch { throw "Invalid user browser runtime metadata: $runtimePath" }
    if ($runtime.schemaVersion -ne 1) { throw 'Unsupported user browser runtime metadata schema.' }
    if ([string]$runtime.protocolVersion -notmatch '^[1-9][0-9]*$') { throw 'User browser protocolVersion must be a positive integer.' }
    if (-not [string]::Equals([string]$runtime.runtime,'shared-dotnet',[StringComparison]::Ordinal)) { throw 'User browser runtime must be shared-dotnet.' }
    $sourceCommit = (Get-Content -LiteralPath $sourceCommitPath -Raw).Trim()
    if ($sourceCommit -notmatch '^[0-9a-fA-F]{40,64}$') { throw "Invalid SOURCE_COMMIT.txt in package: $sourceCommit" }
    if (-not [string]::Equals([string]$runtime.sourceCommit,$sourceCommit,[StringComparison]::OrdinalIgnoreCase)) { throw 'User browser source commit mismatch.' }
    $extensionId = (Get-Content -LiteralPath $extensionIdPath -Raw).Trim()
    if ($extensionId -notmatch '^[a-p]{32}$') { throw "User browser extension ID is invalid: $extensionId" }
    if (-not [string]::Equals([string]$runtime.extensionId,$extensionId,[StringComparison]::Ordinal)) { throw 'User browser runtime extension ID mismatch.' }
    try { $manifest = Get-Content -LiteralPath $extensionManifestPath -Raw | ConvertFrom-Json }
    catch { throw "Invalid user browser extension manifest: $extensionManifestPath" }
    if ($manifest.manifest_version -ne 3) { throw 'User browser extension must use Manifest V3.' }
    $derivedExtensionId = Get-RunHubUserBrowserExtensionId $extensionManifestPath
    if (-not [string]::Equals($derivedExtensionId,$extensionId,[StringComparison]::Ordinal)) { throw "User browser manifest extension ID mismatch: derived $derivedExtensionId, expected $extensionId" }
    foreach ($item in Get-ChildItem -LiteralPath $payloadRoot -Recurse -Force) {
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw "User browser payload contains a reparse point: $($item.FullName)" }
        $relative = $item.FullName.Substring($payloadRoot.TrimEnd('\').Length + 1)
        if ($relative -match '(?i)(?:^|[\\/_.-])(?:private[-_ ]?key|secret|password|credential|token)(?:[\\/_.-]|$)|\.(?:pem|pfx|p12|key)$') {
            throw "Forbidden secret-looking user browser payload member: $relative"
        }
    }
    return [pscustomobject]@{
        PayloadRoot = $payloadRoot
        Runtime = $runtime
        ProtocolVersion = [int]$runtime.protocolVersion
        ExtensionId = $extensionId
        SourceCommit = $sourceCommit
        ProvisionScriptPath = Join-Path $payloadRoot 'install-user-browser.ps1'
    }
}

function Assert-RunHubSharedDotnetRuntime([string]$PackagePath) {
    $runtimeRoot = Join-Path $PackagePath 'dotnet-runtime'
    $manifestPath = Join-Path $runtimeRoot 'RUNTIME.json'
    $dotnetPath = Join-Path $runtimeRoot 'dotnet.exe'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { throw 'Required package member missing: dotnet-runtime\RUNTIME.json' }
    if (-not (Test-Path -LiteralPath $dotnetPath -PathType Leaf)) { throw 'Required package member missing: dotnet-runtime\dotnet.exe' }
    try { $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json }
    catch { throw "Invalid shared .NET runtime manifest: $manifestPath" }
    if ($manifest.schemaVersion -ne 1) { throw 'Unsupported shared .NET runtime manifest schema.' }
    if (-not [string]::Equals([string]$manifest.architecture,'win-x64',[StringComparison]::Ordinal)) { throw 'Shared .NET runtime architecture must be win-x64.' }
    $versionPattern = '^[0-9]+\.[0-9]+\.[0-9]+(?:[-+][A-Za-z0-9.-]+)?$'
    foreach ($property in @('coreRuntimeVersion','windowsDesktopRuntimeVersion','hostFxrVersion')) {
        $value = [string]$manifest.$property
        if ($value -notmatch $versionPattern) { throw "Shared .NET runtime $property is invalid: $value" }
    }
    $hostFxr = Join-Path $runtimeRoot ("host\fxr\$($manifest.hostFxrVersion)\hostfxr.dll")
    $coreLib = Join-Path $runtimeRoot ("shared\Microsoft.NETCore.App\$($manifest.coreRuntimeVersion)\System.Private.CoreLib.dll")
    $desktopLib = Join-Path $runtimeRoot ("shared\Microsoft.WindowsDesktop.App\$($manifest.windowsDesktopRuntimeVersion)\PresentationFramework.dll")
    if (-not (Test-Path -LiteralPath $hostFxr -PathType Leaf)) { throw "Shared .NET runtime hostfxr does not match RUNTIME.json: $hostFxr" }
    if (-not (Test-Path -LiteralPath $coreLib -PathType Leaf)) { throw "Shared .NET runtime Microsoft.NETCore.App does not match RUNTIME.json: $coreLib" }
    if (-not (Test-Path -LiteralPath $desktopLib -PathType Leaf)) { throw "Shared .NET runtime Microsoft.WindowsDesktop.App does not match RUNTIME.json: $desktopLib" }
    return $manifest
}

function Read-RunHubReleaseHash([string]$ArchivePath,[string]$HashPath) {
    if (-not (Test-Path -LiteralPath $ArchivePath -PathType Leaf)) { throw "RunHub release archive not found: $ArchivePath" }
    if (-not (Test-Path -LiteralPath $HashPath -PathType Leaf)) { throw "RunHub SHA-256 metadata not found: $HashPath" }
    $metadata = (Get-Content -LiteralPath $HashPath -Raw).Trim()
    if ($metadata -notmatch '^([0-9a-fA-F]{64})\s+(.+)$') { throw "Invalid RunHub SHA-256 metadata: $HashPath" }
    $expected = $Matches[1].ToLowerInvariant()
    $namedArchive = $Matches[2].Trim().TrimStart('*')
    $archiveName = [IO.Path]::GetFileName($ArchivePath)
    if (-not [string]::Equals($namedArchive,$archiveName,[StringComparison]::OrdinalIgnoreCase)) {
        throw "RunHub SHA-256 metadata names $namedArchive but archive is $archiveName"
    }
    $actual = Get-Sha256Hex $ArchivePath
    if (-not [string]::Equals($actual,$expected,[StringComparison]::OrdinalIgnoreCase)) {
        throw "RunHub SHA-256 integrity check failed: expected $expected, got $actual"
    }
    return $expected
}

function Assert-RunHubPackageMembers([string]$PackagePath) {
    $legacyRequiredFiles = @(
        'RunHub.exe',
        'node.exe',
        'dist\run-hub\index.js',
        'dist\run-hub\telegram\index.js',

        'launcher-payload\RunHubLauncher.exe',
        'control-session-payload\RunHubControlSession.exe',
        'SOURCE_COMMIT.txt'
    )
    foreach ($relative in $legacyRequiredFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $PackagePath $relative) -PathType Leaf)) {
            throw "Required package member missing: $relative"
        }
    }

    $inProcessViewerAssembly = Join-Path $PackagePath 'ChatGPTLive.dll'
    $legacyViewerExecutable = Join-Path $PackagePath 'live-viewer-payload\ChatGPTLive.exe'
    if (-not (Test-Path -LiteralPath $inProcessViewerAssembly -PathType Leaf) -and -not (Test-Path -LiteralPath $legacyViewerExecutable -PathType Leaf)) {
        throw 'Required package member missing: ChatGPTLive.dll (or legacy Live Viewer executable)'
    }
    $stage1Markers = @(
        'RunHub.dll',
        'RunHub.deps.json',
        'RunHub.runtimeconfig.json',
        'dotnet-runtime\RUNTIME.json',
        'dotnet-runtime\dotnet.exe'
    )
    $isStage1 = $false
    foreach ($relative in $stage1Markers) {
        if (Test-Path -LiteralPath (Join-Path $PackagePath $relative) -PathType Leaf) {
            $isStage1 = $true
            break
        }
    }

    if ($isStage1) {
        $stage1RequiredFiles = @(
            'RunHub.dll',
            'RunHub.deps.json',
            'RunHub.runtimeconfig.json',
            'dotnet-runtime\RUNTIME.json',
            'dotnet-runtime\dotnet.exe',

            'control-session-payload\RunHubControlSession.dll',
            'control-session-payload\RunHubAppAdapter.Contracts.dll',
            'control-session-payload\RunHubControlSession.deps.json',
            'control-session-payload\RunHubControlSession.runtimeconfig.json',
            'account-manager-payload\AccountManagerMaintenance.exe',
            'model-browser-payload\ModelBrowser.exe',
            'model-browser-payload\ModelBrowser.dll',
            'model-browser-payload\ModelBrowser.deps.json',
            'model-browser-payload\ModelBrowser.runtimeconfig.json',
            'user-browser-payload\host\UserBrowserNativeHost.exe',
            'user-browser-payload\host\UserBrowserNativeHost.dll',
            'user-browser-payload\host\UserBrowserNativeHost.deps.json',
            'user-browser-payload\host\UserBrowserNativeHost.runtimeconfig.json',
            'user-browser-payload\extension\chromium\manifest.json',
            'user-browser-payload\extension\chromium\EXTENSION_ID.txt',
            'user-browser-payload\extension\chromium\service-worker.js',
            'user-browser-payload\extension\chromium\protocol.js',
            'user-browser-payload\extension\chromium\page-agent.js',
            'user-browser-payload\install-user-browser.ps1',
            'user-browser-payload\USER_BROWSER_RUNTIME.json'
        )
        foreach ($relative in $stage1RequiredFiles) {
            if (-not (Test-Path -LiteralPath (Join-Path $PackagePath $relative) -PathType Leaf)) {
                throw "Required package member missing: $relative"
            }
        }
        if (-not (Test-Path -LiteralPath $inProcessViewerAssembly -PathType Leaf)) {
            foreach ($relative in @(
                'live-viewer-payload\ChatGPTLive.dll',
                'live-viewer-payload\ChatGPTLive.deps.json',
                'live-viewer-payload\ChatGPTLive.runtimeconfig.json'
            )) {
                if (-not (Test-Path -LiteralPath (Join-Path $PackagePath $relative) -PathType Leaf)) {
                    throw "Required package member missing: $relative"
                }
            }
        }
        $null = Assert-RunHubSharedDotnetRuntime $PackagePath
        $null = Assert-RunHubUserBrowserPayload $PackagePath

        $accountManagerRuntimePath = Join-Path $PackagePath 'account-manager-payload\ACCOUNT_MANAGER_RUNTIME.json'
        if (Test-Path -LiteralPath $accountManagerRuntimePath -PathType Leaf) {
            try { $accountManagerRuntime = Get-Content -LiteralPath $accountManagerRuntimePath -Raw | ConvertFrom-Json }
            catch { throw "Invalid AccountManager runtime metadata: $accountManagerRuntimePath" }
            if ($accountManagerRuntime.schemaVersion -ne 1 -or -not [string]::Equals([string]$accountManagerRuntime.runtime,'shared-dotnet',[StringComparison]::Ordinal)) {
                throw 'Unsupported AccountManager runtime metadata.'
            }
            foreach ($relative in @(
                'account-manager-payload\AccountManagerMaintenance.dll',
                'account-manager-payload\AccountManagerMaintenance.deps.json',
                'account-manager-payload\AccountManagerMaintenance.runtimeconfig.json',
                'account-manager-payload\AccountCore.dll'
            )) {
                if (-not (Test-Path -LiteralPath (Join-Path $PackagePath $relative) -PathType Leaf)) {
                    throw "Required package member missing: $relative"
                }
            }
        }
    }

    $sourceCommit = (Get-Content -LiteralPath (Join-Path $PackagePath 'SOURCE_COMMIT.txt') -Raw).Trim()
    if ($sourceCommit -notmatch '^[0-9a-fA-F]{40,64}$') { throw "Invalid SOURCE_COMMIT.txt in package: $sourceCommit" }
    $nodeModules = Join-Path $PackagePath 'node_modules'
    if (-not (Test-Path -LiteralPath $nodeModules -PathType Container)) { throw 'Required package member missing: node_modules' }
    if ($null -eq (Get-ChildItem -LiteralPath $nodeModules -Filter 'package.json' -File -Recurse | Select-Object -First 1)) {
        throw 'Required package member missing: local runtime dependency package.json under node_modules'
    }
    return $sourceCommit
}

function Read-RunHubPointer([string]$InstallRoot,[string]$Name) {
    $path = Join-Path $InstallRoot ($Name + '.json')
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return $null }
    try { $pointer = Get-Content -LiteralPath $path -Raw | ConvertFrom-Json }
    catch { throw "Invalid RunHub pointer JSON: $path" }
    if ([string]::IsNullOrWhiteSpace([string]$pointer.versionPath) -or [string]::IsNullOrWhiteSpace([string]$pointer.sha256) -or [string]::IsNullOrWhiteSpace([string]$pointer.sourceCommit)) {
        throw "Invalid RunHub pointer fields: $path"
    }
    $versionPath = [IO.Path]::GetFullPath([string]$pointer.versionPath).TrimEnd('\')
    $versionsRoot = ([IO.Path]::GetFullPath((Join-Path $InstallRoot 'versions')).TrimEnd('\') + '\')
    if (-not $versionPath.StartsWith($versionsRoot,[StringComparison]::OrdinalIgnoreCase)) { throw "RunHub pointer escapes versions root: $path" }
    if (-not (Test-Path -LiteralPath (Join-Path $versionPath 'RunHub.exe') -PathType Leaf)) { throw "RunHub pointer target is missing RunHub.exe: $path" }
    return [pscustomobject]@{ versionPath=$versionPath; sha256=[string]$pointer.sha256; sourceCommit=[string]$pointer.sourceCommit }
}

function Write-RunHubPointer([string]$InstallRoot,[string]$Name,[object]$Pointer) {
    New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null
    $path = Join-Path $InstallRoot ($Name + '.json')
    $temp = Join-Path $InstallRoot ($Name + '.json.tmp-' + [Guid]::NewGuid().ToString('N'))
    $backup = Join-Path $InstallRoot ($Name + '.json.bak-' + [Guid]::NewGuid().ToString('N'))
    $json = [ordered]@{ versionPath=[string]$Pointer.versionPath; sha256=[string]$Pointer.sha256; sourceCommit=[string]$Pointer.sourceCommit } | ConvertTo-Json -Depth 4
    try {
        [IO.File]::WriteAllText($temp,$json + [Environment]::NewLine,[Text.UTF8Encoding]::new($false))
        if (Test-Path -LiteralPath $path -PathType Leaf) { [IO.File]::Replace($temp,$path,$backup) }
        else { [IO.File]::Move($temp,$path) }
    } finally {
        if (Test-Path -LiteralPath $temp -PathType Leaf) { [IO.File]::Delete($temp) }
        if (Test-Path -LiteralPath $backup -PathType Leaf) { [IO.File]::Delete($backup) }
    }
}

function Promote-RunHubPointer([string]$InstallRoot,[object]$Candidate) {
    $current = Read-RunHubPointer $InstallRoot 'current'
    if ($null -ne $current) {
        $currentPath = [IO.Path]::GetFullPath([string]$current.versionPath).TrimEnd('\')
        $candidatePath = [IO.Path]::GetFullPath([string]$Candidate.versionPath).TrimEnd('\')
        if ([string]::Equals($currentPath,$candidatePath,[StringComparison]::OrdinalIgnoreCase)) {
            Write-RunHubPointer $InstallRoot 'current' $Candidate
            return $current
        }
        Write-RunHubPointer $InstallRoot 'previous' $current
    }
    Write-RunHubPointer $InstallRoot 'current' $Candidate
    return $current
}

function Restore-RunHubPointer([string]$InstallRoot,[object]$Previous) {
    $currentPath = Join-Path $InstallRoot 'current.json'
    if ($null -eq $Previous) {
        if (Test-Path -LiteralPath $currentPath -PathType Leaf) { Remove-Item -LiteralPath $currentPath -Force }
        return
    }
    Write-RunHubPointer $InstallRoot 'current' $Previous
}

function Resolve-RunHubRuntimeSid([string]$Identity) {
    if ([string]::IsNullOrWhiteSpace($Identity)) { throw 'RunHub runtime identity is required' }
    $trimmed = $Identity.Trim()
    if ($trimmed -match '^S-1-') { return $trimmed }
    try { return ([Security.Principal.NTAccount]::new($trimmed)).Translate([Security.Principal.SecurityIdentifier]).Value }
    catch { throw "RunHub runtime identity could not be resolved: $trimmed" }
}

function Test-RunHubRuntimeStateAcl([string]$StateRoot,[string]$Sid) {
    if ([string]::IsNullOrWhiteSpace($StateRoot) -or [string]::IsNullOrWhiteSpace($Sid)) { return $false }
    if (-not (Test-Path -LiteralPath $StateRoot -PathType Container)) { return $false }
    try {
        $acl = Get-Acl -LiteralPath $StateRoot
        $modify = [Security.AccessControl.FileSystemRights]::Modify
        $requiredInheritance = [Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [Security.AccessControl.InheritanceFlags]::ObjectInherit
        foreach ($rule in @($acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier]))) {
            if ($rule.AccessControlType -ne [Security.AccessControl.AccessControlType]::Allow) { continue }
            if ($rule.IdentityReference.Value -ne $Sid) { continue }
            if (($rule.FileSystemRights -band $modify) -ne $modify) { continue }
            if (($rule.InheritanceFlags -band $requiredInheritance) -ne $requiredInheritance) { continue }
            return $true
        }
    } catch { return $false }
    return $false
}

function Ensure-RunHubRuntimeStateAcl([string]$InstallRoot,[string]$RuntimeIdentity) {
    $stateRoot = Join-Path $InstallRoot 'state'
    New-Item -ItemType Directory -Path $stateRoot -Force | Out-Null
    $sid = Resolve-RunHubRuntimeSid $RuntimeIdentity
    if (Test-RunHubRuntimeStateAcl $stateRoot $sid) { return }
    $icacls = Join-Path $env:SystemRoot 'System32\icacls.exe'
    if (-not (Test-Path -LiteralPath $icacls -PathType Leaf)) { throw "icacls.exe not found: $icacls" }
    & $icacls $stateRoot /grant ('*' + $sid + ':(OI)(CI)(M)') /Q | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "RunHub state ACL grant failed for $sid (icacls exit $LASTEXITCODE)" }
}

function Test-RunHubCoreHealthRecord([string]$HealthPath,[int]$ExpectedPid,[int]$MaxHeartbeatAgeSeconds=10,[DateTimeOffset]$NowUtc=[DateTimeOffset]::UtcNow) {
    if ($ExpectedPid -le 0 -or $MaxHeartbeatAgeSeconds -le 0) { return $false }
    try { $health = Get-Content -LiteralPath $HealthPath -Raw | ConvertFrom-Json }
    catch { return $false }
    if ($health.schemaVersion -ne 1 -or [string]$health.state -ne 'running' -or [int]$health.pid -ne $ExpectedPid) { return $false }
    $heartbeat = [DateTimeOffset]::MinValue
    if (-not [DateTimeOffset]::TryParse([string]$health.heartbeatAt,[ref]$heartbeat)) { return $false }
    $ageSeconds = ($NowUtc.ToUniversalTime() - $heartbeat.ToUniversalTime()).TotalSeconds
    return ($ageSeconds -ge -5 -and $ageSeconds -le $MaxHeartbeatAgeSeconds)
}
function Reset-RunHubVersionAcl([string]$VersionPath) {
    $icacls = Join-Path $env:SystemRoot 'System32\icacls.exe'
    if (-not (Test-Path -LiteralPath $icacls -PathType Leaf)) { throw "icacls.exe not found: $icacls" }
    & $icacls $VersionPath /reset /T /Q | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "RunHub version ACL normalization failed for $VersionPath (icacls exit $LASTEXITCODE)" }
}

function Install-RunHubReleaseFiles([string]$ArchivePath,[string]$HashPath,[string]$InstallRoot,[string]$VersionTag) {
    if ($VersionTag -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw "Invalid RunHub version tag: $VersionTag" }
    $ArchivePath = [IO.Path]::GetFullPath($ArchivePath)
    $HashPath = [IO.Path]::GetFullPath($HashPath)
    $InstallRoot = [IO.Path]::GetFullPath($InstallRoot).TrimEnd('\')
    $expectedHash = Read-RunHubReleaseHash $ArchivePath $HashPath
    $versionsRoot = Join-Path $InstallRoot 'versions'
    $versionPath = Join-Path $versionsRoot $VersionTag
    $installedHashPath = Join-Path $versionPath '.release-sha256'

    if (Test-Path -LiteralPath $versionPath -PathType Container) {
        if (-not (Test-Path -LiteralPath $installedHashPath -PathType Leaf)) { throw "Existing RunHub version has no release hash marker: $versionPath" }
        $installedHash = (Get-Content -LiteralPath $installedHashPath -Raw).Trim()
        if (-not [string]::Equals($installedHash,$expectedHash,[StringComparison]::OrdinalIgnoreCase)) {
            throw "Existing RunHub version hash differs for $VersionTag"
        }
        $sourceCommit = Assert-RunHubPackageMembers $versionPath
        Reset-RunHubVersionAcl $versionPath
        return [pscustomobject]@{ VersionPath=$versionPath; Sha256=$expectedHash; SourceCommit=$sourceCommit; AlreadyInstalled=$true }
    }

    # Prepare on the destination volume: moving a directory across volumes can silently
    # lose long-path files through the PowerShell provider. Reject unsupported paths
    # before writing anything, and promote only a complete directory by atomic rename.
    $candidatePath = Join-Path $versionsRoot ('.prepare-' + [Guid]::NewGuid().ToString('N').Substring(0,12))
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip=[IO.Compression.ZipFile]::OpenRead($ArchivePath)
    try {
        $prefix=$versionPath.TrimEnd('\')+'\'
        $seen=[Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach($entry in $zip.Entries){
            $name=$entry.FullName.Replace('/','\').TrimEnd('\')
            if([string]::IsNullOrWhiteSpace($name) -or [IO.Path]::IsPathRooted($name) -or $name -match ':' -or ($name.Split('\') -contains '..')){throw "RUNHUB_INVALID_ARCHIVE_PATH: $name"}
            $dest=[IO.Path]::GetFullPath((Join-Path $versionPath $name))
            if(-not $dest.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase) -or -not $seen.Add($dest)){throw "RUNHUB_INVALID_ARCHIVE_PATH: $name"}
            $staged=Join-Path $candidatePath $name
            if($dest.Length -ge 260 -or $staged.Length -ge 260){throw "RUNHUB_INSTALL_PATH_TOO_LONG: $dest"}
        }
    }finally{$zip.Dispose()}
    try {
        New-Item -ItemType Directory -Path $versionsRoot -Force -ErrorAction Stop | Out-Null
        if(Test-Path -LiteralPath $candidatePath){throw "RunHub staging path already exists: $candidatePath"}
        [IO.Compression.ZipFile]::ExtractToDirectory($ArchivePath,$candidatePath)
        $sourceCommit = Assert-RunHubPackageMembers $candidatePath
        Reset-RunHubVersionAcl $candidatePath
        [IO.File]::WriteAllText((Join-Path $candidatePath '.release-sha256'),$expectedHash + [Environment]::NewLine,[Text.UTF8Encoding]::new($false))
        if (Test-Path -LiteralPath $versionPath) { throw "RunHub version appeared during install: $versionPath" }
        [IO.Directory]::Move($candidatePath,$versionPath)
        $candidatePath = ''
        return [pscustomobject]@{ VersionPath=$versionPath; Sha256=$expectedHash; SourceCommit=$sourceCommit; AlreadyInstalled=$false }
    } finally {
        if (-not [string]::IsNullOrWhiteSpace($candidatePath) -and (Test-Path -LiteralPath $candidatePath)) {
            Remove-Item -LiteralPath $candidatePath -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Resolve-RunHubUserBrowserRoot([string]$ProductionRoot,[string]$UserBrowserRootOverride='') {
    if ([string]::IsNullOrWhiteSpace($ProductionRoot)) { throw 'User browser production root is required.' }
    if ([string]::IsNullOrWhiteSpace($UserBrowserRootOverride)) {
        return [IO.Path]::GetFullPath((Join-Path $ProductionRoot 'UserBrowser')).TrimEnd('\')
    }
    if (-not [IO.Path]::IsPathRooted($UserBrowserRootOverride)) { throw 'User browser root override must be an absolute path.' }
    return [IO.Path]::GetFullPath($UserBrowserRootOverride).TrimEnd('\')
}

function Assert-RunHubUserBrowserDirectoryCopy([string]$SourcePath,[string]$DestinationPath) {
    if (-not (Test-Path -LiteralPath $SourcePath -PathType Container) -or -not (Test-Path -LiteralPath $DestinationPath -PathType Container)) {
        throw "User browser staged directory is missing: $DestinationPath"
    }
    $sourceFiles = @(Get-ChildItem -LiteralPath $SourcePath -Recurse -Force -File)
    $destinationFiles = @(Get-ChildItem -LiteralPath $DestinationPath -Recurse -Force -File)
    if ($sourceFiles.Count -ne $destinationFiles.Count) { throw "User browser staged file count mismatch: $SourcePath" }
    $sourcePrefix = [IO.Path]::GetFullPath($SourcePath).TrimEnd('\') + '\'
    foreach ($sourceFile in $sourceFiles) {
        $relative = $sourceFile.FullName.Substring($sourcePrefix.Length)
        $destinationFile = Join-Path $DestinationPath $relative
        if (-not (Test-Path -LiteralPath $destinationFile -PathType Leaf)) { throw "User browser staged file missing: $relative" }
        $sourceHash = Get-Sha256Hex $sourceFile.FullName
        $destinationHash = Get-Sha256Hex $destinationFile
        if (-not [string]::Equals($sourceHash,$destinationHash,[StringComparison]::OrdinalIgnoreCase)) { throw "User browser staged file hash mismatch: $relative" }
    }
}

function Move-RunHubUserBrowserFile([string]$Source,[string]$Destination) {
    # A browser or agent may briefly hold one exact metadata file.
    # Retry only Windows sharing/lock violations; never widen the target,
    # delete files, change ACLs, or ignore unrelated errors.
    $deadline=[DateTimeOffset]::UtcNow.AddSeconds(8)
    while($true) {
        try {
            [IO.File]::Move($Source,$Destination)
            return
        } catch {
            # PowerShell wraps [IO.File]::Move exceptions in
            # MethodInvocationException. Inspect the actual .NET root cause.
            $rootCause=$_.Exception.GetBaseException()
            $code=$rootCause.HResult -band 0xffff
            if($rootCause -isnot [System.IO.IOException] -or
               $code -notin @(32,33) -or [DateTimeOffset]::UtcNow -ge $deadline) {
                throw "User browser file move failed: source='$Source', destination='$Destination', WindowsError=$code; $($rootCause.Message)"
            }
            Start-Sleep -Milliseconds 350
        }
    }
}

function Stop-RunHubUserBrowserCanonicalHost([string]$ExpectedHostExe) {
    if([string]::IsNullOrWhiteSpace($ExpectedHostExe)){return}
    $expected=[IO.Path]::GetFullPath($ExpectedHostExe)
    if([IO.Path]::GetFileName($expected) -cne 'UserBrowserNativeHost.exe'){throw 'Unexpected User Browser host executable name.'}
    # Native messaging restarts automatically. Never stop the browser or unrelated executables.
    foreach($candidate in @(Get-CimInstance Win32_Process -Filter "Name='UserBrowserNativeHost.exe'" -ErrorAction Stop)){
        if(-not [string]::Equals([string]$candidate.ExecutablePath,$expected,[StringComparison]::OrdinalIgnoreCase)){continue}
        $pidToStop=[int]$candidate.ProcessId
        $live=Get-CimInstance Win32_Process -Filter ("ProcessId={0}" -f $pidToStop) -ErrorAction Stop
        if($null -eq $live -or -not [string]::Equals([string]$live.ExecutablePath,$expected,[StringComparison]::OrdinalIgnoreCase)){continue}
        $stopped=Stop-Process -Id $pidToStop -Force -PassThru -ErrorAction Stop
        if(-not $stopped.WaitForExit(8000)){throw "User Browser native host pid=$pidToStop did not exit in time."}
        Write-Host ("USER_BROWSER_CANONICAL_HOST_STOPPED pid={0}" -f $pidToStop)
    }
}
function Move-RunHubUserBrowserDirectory([string]$Source,[string]$Destination,[string]$CanonicalHostExe='') {
    # Chromium native messaging can lock only the canonical host directory
    # after RunHub stops. Retry exact sharing violations with bounded attempts.
    $deadline=[DateTimeOffset]::UtcNow.AddSeconds(12)
    while($true){
        try{
            [IO.Directory]::Move($Source,$Destination)
            return
        }catch{
            $rootCause=$_.Exception.GetBaseException()
            $code=$rootCause.HResult -band 0xffff
            if($rootCause -isnot [System.IO.IOException] -or
               $code -notin @(32,33) -or [DateTimeOffset]::UtcNow -ge $deadline){
                throw "User browser directory move failed: source='$Source', destination='$Destination', WindowsError=$code; $($rootCause.Message)"
            }
            if(-not [string]::IsNullOrWhiteSpace($CanonicalHostExe)){
                Stop-RunHubUserBrowserCanonicalHost $CanonicalHostExe
            }
            Start-Sleep -Milliseconds 350
        }
    }
}
function Test-RunHubUserBrowserUnchanged([string]$PackagePath,[string]$CanonicalRoot,[string]$ExtensionId,[int]$ProtocolVersion) {
    # Never swap a live browser's directories if the signed package's
    # unchanged files and currently provisioned identity already match.
    try {
        $payload=Join-Path $PackagePath 'user-browser-payload'
        $currentPointer=Read-RunHubPointer (Split-Path -Parent (Split-Path -Parent $PackagePath)) 'current'
        if($null -eq $currentPointer){return $false}
        $oldProvision=Join-Path ([string]$currentPointer.versionPath) 'user-browser-payload\install-user-browser.ps1'
        $newProvision=Join-Path $payload 'install-user-browser.ps1'
        # A provisioning script revision must not force replacement of identical live browser binaries.
        # The actual host/extension, protocol, manifest and registrations are validated below.
        if(-not (Test-Path -LiteralPath $oldProvision -PathType Leaf) -or
           -not (Test-Path -LiteralPath $newProvision -PathType Leaf)){return $false}
        $required=@(
            'USER_BROWSER_RUNTIME.json',
            'host\UserBrowserNativeHost.exe',
            'host\UserBrowserNativeHost.dll',
            'host\UserBrowserNativeHost.deps.json',
            'host\UserBrowserNativeHost.runtimeconfig.json',
            'extension\chromium\EXTENSION_ID.txt',
            'extension\chromium\manifest.json',
            'extension\chromium\protocol.js',
            'extension\chromium\service-worker.js',
            'extension\chromium\page-agent.js'
        )
        foreach($relative in $required){
            $source=Join-Path $payload $relative
            $installed=Join-Path $CanonicalRoot $relative
            if(-not (Test-Path -LiteralPath $installed -PathType Leaf) -or
               (Get-Sha256Hex $source) -ne (Get-Sha256Hex $installed)){return $false}
        }
        $manifestPath=Join-Path $CanonicalRoot 'host\native-host.json'
        $statePath=Join-Path $CanonicalRoot 'state\install-state.json'
        if(-not (Test-Path -LiteralPath $manifestPath -PathType Leaf) -or
           -not (Test-Path -LiteralPath $statePath -PathType Leaf)){return $false}
        $manifest=Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
        $state=Get-Content -LiteralPath $statePath -Raw | ConvertFrom-Json
        $hostExe=Join-Path $CanonicalRoot 'host\UserBrowserNativeHost.exe'
        $origin="chrome-extension://$ExtensionId/"
        if($manifest.name -ne 'com.desktopcommander.user_browser' -or
           $manifest.type -ne 'stdio' -or $manifest.path -ne $hostExe -or
           @($manifest.allowed_origins).Count -ne 1 -or
           @($manifest.allowed_origins)[0] -cne $origin -or
           $state.schemaVersion -ne 1 -or $state.protocolVersion -ne $ProtocolVersion -or
           $state.extensionId -cne $ExtensionId -or
           $state.nativeHostManifest -ne $manifestPath){return $false}
        $sid=[string]$state.targetUser.sid
        if($sid -notmatch '^S-1-[0-9-]+$'){return $false}
        foreach($relative in @('Google\Chrome','Microsoft\Edge','Vivaldi')){
            $key="Registry::HKEY_USERS\$sid\Software\$relative\NativeMessagingHosts\com.desktopcommander.user_browser"
            if(-not (Test-Path -LiteralPath $key) -or
               [string](Get-Item -LiteralPath $key).GetValue('') -ne $manifestPath){return $false}
        }
        return $true
    } catch {
        Write-Verbose "Existing User Browser cannot be reused: $($_.Exception.Message)"
        return $false
    }
}

function Install-RunHubUserBrowserPayload(
    [string]$PackagePath,
    [string]$ProductionRoot,
    [string]$ExpectedPackageSha256,
    [int]$SupportedProtocolMin,
    [int]$SupportedProtocolMax,
    [string]$ProvisionScriptPath='',
    [string]$UserBrowserRootOverride=''
) {
    if ($SupportedProtocolMin -lt 1 -or $SupportedProtocolMax -lt $SupportedProtocolMin) { throw 'User browser supported protocol range is invalid.' }
    $PackagePath = [IO.Path]::GetFullPath($PackagePath).TrimEnd('\')
    $ExpectedPackageSha256 = ([string]$ExpectedPackageSha256).Trim().ToLowerInvariant()
    if ($ExpectedPackageSha256 -notmatch '^[0-9a-f]{64}$') { throw 'Expected user browser package SHA-256 is invalid.' }
    $packageHashPath = Join-Path $PackagePath '.release-sha256'
    if (-not (Test-Path -LiteralPath $packageHashPath -PathType Leaf)) { throw 'Verified RunHub package hash marker is missing.' }
    $packageHash = (Get-Content -LiteralPath $packageHashPath -Raw).Trim().ToLowerInvariant()
    if (-not [string]::Equals($packageHash,$ExpectedPackageSha256,[StringComparison]::Ordinal)) { throw 'User browser package hash does not match the verified RunHub release.' }

    $payload = Assert-RunHubUserBrowserPayload $PackagePath
    if ($payload.ProtocolVersion -lt $SupportedProtocolMin -or $payload.ProtocolVersion -gt $SupportedProtocolMax) {
        throw "USER_BROWSER_PROTOCOL_UNSUPPORTED: package protocol $($payload.ProtocolVersion) is outside supported range $SupportedProtocolMin..$SupportedProtocolMax."
    }
    $payloadRoot = [IO.Path]::GetFullPath([string]$payload.PayloadRoot).TrimEnd('\')
    $requiredPayloadFiles = @(
        'host\UserBrowserNativeHost.exe',
        'host\UserBrowserNativeHost.dll',
        'host\UserBrowserNativeHost.deps.json',
        'host\UserBrowserNativeHost.runtimeconfig.json',
        'extension\chromium\manifest.json',
        'extension\chromium\EXTENSION_ID.txt',
        'extension\chromium\protocol.js',
        'extension\chromium\service-worker.js',
        'extension\chromium\page-agent.js',
        'install-user-browser.ps1',
        'USER_BROWSER_RUNTIME.json'
    )
    foreach ($relative in $requiredPayloadFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $payloadRoot $relative) -PathType Leaf)) { throw "Required user browser payload member missing: $relative" }
    }
    if ([string]::IsNullOrWhiteSpace($ProvisionScriptPath)) { $ProvisionScriptPath = [string]$payload.ProvisionScriptPath }
    $ProvisionScriptPath = [IO.Path]::GetFullPath($ProvisionScriptPath)
    if (-not (Test-Path -LiteralPath $ProvisionScriptPath -PathType Leaf)) { throw "User browser provisioning script is missing: $ProvisionScriptPath" }

    $canonicalRoot = Resolve-RunHubUserBrowserRoot $ProductionRoot $UserBrowserRootOverride
    $versionsRoot = [IO.Path]::GetFullPath((Split-Path -Parent $PackagePath)).TrimEnd('\') + '\'
    if ($canonicalRoot.StartsWith($versionsRoot,[StringComparison]::OrdinalIgnoreCase)) { throw 'User browser canonical root must not be inside an immutable RunHub versions directory.' }
    $installRoot = [IO.Path]::GetFullPath((Split-Path -Parent (Split-Path -Parent $PackagePath))).TrimEnd('\')
    $installRootPrefix = $installRoot + '\'
    if ([string]::Equals($canonicalRoot,$installRoot,[StringComparison]::OrdinalIgnoreCase) -or $canonicalRoot.StartsWith($installRootPrefix,[StringComparison]::OrdinalIgnoreCase) -or $installRoot.StartsWith(($canonicalRoot + '\'),[StringComparison]::OrdinalIgnoreCase)) {
        throw 'User browser canonical root must be independent from the SuperWorker install root.'
    }
    $packagePrefix = $PackagePath + '\'
    if ($canonicalRoot.StartsWith($packagePrefix,[StringComparison]::OrdinalIgnoreCase)) { throw 'User browser canonical root must not be inside the versioned RunHub package.' }

    # The user can keep Vivaldi open if the exact installed browser payload
    # already matches this verified release. Never touch its live directories.
    if(Test-RunHubUserBrowserUnchanged $PackagePath $canonicalRoot $payload.ExtensionId $payload.ProtocolVersion){
        # Keep the return pipeline empty: caller must receive a null
        # rollback snapshot when nothing was replaced.
        Write-Host 'USER_BROWSER_REUSED_IDENTICAL_PAYLOAD=1'
        return $null
    }

    $stageRoot = $canonicalRoot + '.stage-' + [Guid]::NewGuid().ToString('N')
    $backupRoot = $canonicalRoot + '.backup-' + [Guid]::NewGuid().ToString('N')
    $canonicalHost = Join-Path $canonicalRoot 'host'
    $canonicalExtension = Join-Path $canonicalRoot 'extension\chromium'
    $canonicalRuntime = Join-Path $canonicalRoot 'USER_BROWSER_RUNTIME.json'
    $canonicalInstallState = Join-Path $canonicalRoot 'state\install-state.json'
    $stageHost = Join-Path $stageRoot 'host'
    $stageExtension = Join-Path $stageRoot 'extension\chromium'
    $stageRuntime = Join-Path $stageRoot 'USER_BROWSER_RUNTIME.json'
    $backupHost = Join-Path $backupRoot 'host'
    $backupExtension = Join-Path $backupRoot 'extension\chromium'
    $backupRuntime = Join-Path $backupRoot 'USER_BROWSER_RUNTIME.json'
    $backupInstallState = Join-Path $backupRoot 'state\install-state.json'
    $snapshot = $null

    try {
        $canonicalParent = Split-Path -Parent $canonicalRoot
        if ([string]::IsNullOrWhiteSpace($canonicalParent)) { throw "User browser canonical root has no parent: $canonicalRoot" }
        if (-not (Test-Path -LiteralPath $canonicalParent -PathType Container)) {
            New-Item -ItemType Directory -Path $canonicalParent -Force -ErrorAction Stop | Out-Null
        }
        New-Item -ItemType Directory -Path $stageRoot -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $payloadRoot 'host') -Destination $stageRoot -Recurse -Force -ErrorAction Stop
        New-Item -ItemType Directory -Path (Join-Path $stageRoot 'extension') -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $payloadRoot 'extension\chromium') -Destination (Join-Path $stageRoot 'extension') -Recurse -Force -ErrorAction Stop
        Copy-Item -LiteralPath (Join-Path $payloadRoot 'USER_BROWSER_RUNTIME.json') -Destination $stageRoot -Force -ErrorAction Stop
        Assert-RunHubUserBrowserDirectoryCopy (Join-Path $payloadRoot 'host') $stageHost
        Assert-RunHubUserBrowserDirectoryCopy (Join-Path $payloadRoot 'extension\chromium') $stageExtension
        if (-not [string]::Equals((Get-Sha256Hex (Join-Path $payloadRoot 'USER_BROWSER_RUNTIME.json')),(Get-Sha256Hex $stageRuntime),[StringComparison]::OrdinalIgnoreCase)) {
            throw 'User browser runtime metadata staging hash mismatch.'
        }

        New-Item -ItemType Directory -Path $canonicalRoot,(Join-Path $canonicalRoot 'state'),(Join-Path $canonicalRoot 'extension') -Force | Out-Null
        New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
        $snapshot = [pscustomobject]@{
            CanonicalRoot=$canonicalRoot; BackupRoot=$backupRoot; StageRoot=$stageRoot
            BackedUpHost=$false; BackedUpExtension=$false; BackedUpRuntime=$false; BackedUpInstallState=$false
            InstalledHost=$false; InstalledExtension=$false; InstalledRuntime=$false; ProvisionStarted=$false
        }

        if (Test-Path -LiteralPath $canonicalHost -PathType Container) {
            # Stop only the exact canonical native host before moving the directory.
            # Otherwise the executable can remain locked inside the backup.
            Stop-RunHubUserBrowserCanonicalHost (Join-Path $canonicalHost 'UserBrowserNativeHost.exe')
            Move-RunHubUserBrowserDirectory $canonicalHost $backupHost (Join-Path $canonicalHost 'UserBrowserNativeHost.exe')
            $snapshot.BackedUpHost = $true
        }
        if (Test-Path -LiteralPath $canonicalExtension -PathType Container) {
            New-Item -ItemType Directory -Path (Split-Path -Parent $backupExtension) -Force | Out-Null
            Move-RunHubUserBrowserDirectory $canonicalExtension $backupExtension
            $snapshot.BackedUpExtension = $true
        }
        if (Test-Path -LiteralPath $canonicalRuntime -PathType Leaf) {
            Move-RunHubUserBrowserFile $canonicalRuntime $backupRuntime
            $snapshot.BackedUpRuntime = $true
        }
        if (Test-Path -LiteralPath $canonicalInstallState -PathType Leaf) {
            New-Item -ItemType Directory -Path (Split-Path -Parent $backupInstallState) -Force | Out-Null
            Move-RunHubUserBrowserFile $canonicalInstallState $backupInstallState
            $snapshot.BackedUpInstallState = $true
        }

        Move-RunHubUserBrowserDirectory $stageHost $canonicalHost
        $snapshot.InstalledHost = $true
        Move-RunHubUserBrowserDirectory $stageExtension $canonicalExtension
        $snapshot.InstalledExtension = $true
        Move-RunHubUserBrowserFile $stageRuntime $canonicalRuntime
        $snapshot.InstalledRuntime = $true

        $snapshot.ProvisionStarted = $true
        $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $provisionOutput = & $powershell -NoProfile -ExecutionPolicy Bypass -File $ProvisionScriptPath -Mode Provision -UserBrowserRoot $canonicalRoot 2>&1
        $provisionExit = $LASTEXITCODE
        if ($provisionExit -ne 0) { throw "User browser Provision failed (exit $provisionExit): $($provisionOutput -join ' ')" }
        return $snapshot
    } catch {
        $failure = $_.Exception.Message
        if ($null -ne $snapshot) {
            try { Restore-RunHubUserBrowserPayload -Snapshot $snapshot }
            catch { $failure += '; user browser rollback failed: ' + $_.Exception.Message }
        }
        throw "User browser canonical install failed: $failure"
    } finally {
        if (Test-Path -LiteralPath $stageRoot -PathType Container) { Remove-Item -LiteralPath $stageRoot -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

function Restore-RunHubUserBrowserPayload([object]$Snapshot) {
    if ($null -eq $Snapshot) { return }
    $canonicalRoot = [string]$Snapshot.CanonicalRoot
    $backupRoot = [string]$Snapshot.BackupRoot
    $canonicalHost = Join-Path $canonicalRoot 'host'
    $canonicalExtension = Join-Path $canonicalRoot 'extension\chromium'
    $canonicalRuntime = Join-Path $canonicalRoot 'USER_BROWSER_RUNTIME.json'
    $canonicalInstallState = Join-Path $canonicalRoot 'state\install-state.json'
    $backupHost = Join-Path $backupRoot 'host'
    $backupExtension = Join-Path $backupRoot 'extension\chromium'
    $backupRuntime = Join-Path $backupRoot 'USER_BROWSER_RUNTIME.json'
    $backupInstallState = Join-Path $backupRoot 'state\install-state.json'

    if ($Snapshot.InstalledHost -and (Test-Path -LiteralPath $canonicalHost -PathType Container)) { Stop-RunHubUserBrowserCanonicalHost (Join-Path $canonicalHost 'UserBrowserNativeHost.exe'); Remove-Item -LiteralPath $canonicalHost -Recurse -Force }
    if ($Snapshot.InstalledExtension -and (Test-Path -LiteralPath $canonicalExtension -PathType Container)) { Remove-Item -LiteralPath $canonicalExtension -Recurse -Force }
    if ($Snapshot.InstalledRuntime -and (Test-Path -LiteralPath $canonicalRuntime -PathType Leaf)) { Remove-Item -LiteralPath $canonicalRuntime -Force }
    if ($Snapshot.ProvisionStarted -and (Test-Path -LiteralPath $canonicalInstallState -PathType Leaf)) { Remove-Item -LiteralPath $canonicalInstallState -Force }

    if ($Snapshot.BackedUpHost -and (Test-Path -LiteralPath $backupHost -PathType Container)) { Move-RunHubUserBrowserDirectory $backupHost $canonicalHost }
    if ($Snapshot.BackedUpExtension -and (Test-Path -LiteralPath $backupExtension -PathType Container)) { Move-RunHubUserBrowserDirectory $backupExtension $canonicalExtension }
    if ($Snapshot.BackedUpRuntime -and (Test-Path -LiteralPath $backupRuntime -PathType Leaf)) { Move-RunHubUserBrowserFile $backupRuntime $canonicalRuntime }
    if ($Snapshot.BackedUpInstallState -and (Test-Path -LiteralPath $backupInstallState -PathType Leaf)) { Move-RunHubUserBrowserFile $backupInstallState $canonicalInstallState }
    if (Test-Path -LiteralPath $backupRoot -PathType Container) { Remove-Item -LiteralPath $backupRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

function Complete-RunHubUserBrowserPayload([object]$Snapshot) {
    if ($null -eq $Snapshot) { return $true }
    $backupRoot = [string]$Snapshot.BackupRoot
    if (-not (Test-Path -LiteralPath $backupRoot -PathType Container)) { return $true }
    # An exited native-host image may remain locked briefly. Retry only the
    # unique product-owned backup directory and retain it if cleanup cannot finish.
    $deadline=[DateTimeOffset]::UtcNow.AddSeconds(12)
    while($true){
        try {
            Remove-Item -LiteralPath $backupRoot -Recurse -Force -ErrorAction Stop
            return $true
        } catch {
            if([DateTimeOffset]::UtcNow -ge $deadline){
                Write-Warning "User browser rollback backup retained for manual cleanup: $backupRoot ($($_.Exception.Message))"
                return $false
            }
            Start-Sleep -Milliseconds 450
        }
    }
}
