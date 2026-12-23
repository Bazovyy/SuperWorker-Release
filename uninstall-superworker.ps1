param(
    [switch]$ExplicitUserRequest,
    [Parameter(Mandatory=$true)][string]$ConfirmComputerName,
    [string]$RunHubRoot='C:\ProgramData\DesktopCommander\SuperWorker',
    [string]$ModelBrowserRoot='C:\ProgramData\DesktopCommander\ModelBrowser',
    [string]$NetworkTransportRoot='C:\ProgramData\DesktopCommander\NetworkTransport',
    [string]$UserBrowserRoot='C:\ProgramData\DesktopCommander\UserBrowser',
    [string]$RunHubServiceName='DesktopCommander-SuperWorker',
    [switch]$PlanOnly,
    [string]$ApprovedPlanHash=''
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$UserBrowserNativeHostName='UserBrowserNativeHost.exe'
$UserBrowserNativeHostId='com.desktopcommander.user_browser'

if(-not $ExplicitUserRequest){throw 'EXPLICIT_USER_REQUEST_REQUIRED: explicit user request required.'}
if($ConfirmComputerName -cne $env:COMPUTERNAME){throw "COMPUTER_NAME_CONFIRMATION_MISMATCH: expected $env:COMPUTERNAME"}

function Normalize-Root([string]$Path){[IO.Path]::GetFullPath($Path).TrimEnd('\')}
function Test-PathUnderRoot([string]$Candidate,[string]$Root){
    if([string]::IsNullOrWhiteSpace($Candidate) -or [string]::IsNullOrWhiteSpace($Root)){return $false}
    $full=[IO.Path]::GetFullPath($Candidate)
    $prefix=(Normalize-Root $Root)+[IO.Path]::DirectorySeparatorChar
    $full.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)
}
function Is-Administrator(){
    $id=[Security.Principal.WindowsIdentity]::GetCurrent()
    ([Security.Principal.WindowsPrincipal]$id).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Get-NonSpecialUserProfiles {
    @(
        Get-CimInstance Win32_UserProfile -ErrorAction SilentlyContinue |
            Where-Object {
                -not $_.Special -and
                ([string]$_.SID -match '^S-1-[0-9-]+$') -and
                -not [string]::IsNullOrWhiteSpace([string]$_.LocalPath)
            }
    )
}
function Get-UserBrowserRegistryKeys {
    $families=@(
        [ordered]@{browserFamily='chrome';relativePath="Software\Google\Chrome\NativeMessagingHosts\$UserBrowserNativeHostId"},
        [ordered]@{browserFamily='edge';relativePath="Software\Microsoft\Edge\NativeMessagingHosts\$UserBrowserNativeHostId"},
        [ordered]@{browserFamily='vivaldi';relativePath="Software\Vivaldi\NativeMessagingHosts\$UserBrowserNativeHostId"}
    )
    $targets=@()
    foreach($profile in Get-NonSpecialUserProfiles){
        $sid=[string]$profile.SID
        foreach($family in $families){
            $targets += [ordered]@{
                sid=$sid
                browserFamily=$family.browserFamily
                key="HKEY_USERS\$sid\$($family.relativePath)"
            }
        }
    }
    @($targets)
}
function Get-RunHubServiceRecord([string]$Name){
    $escaped=$Name.Replace("'","''")
    Get-CimInstance -ClassName Win32_Service -Filter ("Name='{0}'" -f $escaped) -ErrorAction Stop
}
function Get-ExpectedRunHubServicePath([string]$Root){
    $launcher=Join-Path (Normalize-Root $Root) 'launcher\RunHubLauncher.exe'
    '"' + $launcher + '" --service'
}
function Test-OwnedRunHubService($Service,[string]$ExpectedName,[string]$Root){
    if($null -eq $Service){return $false}
    if(-not [string]::Equals([string]$Service.Name,$ExpectedName,[StringComparison]::OrdinalIgnoreCase)){return $false}
    if(-not [string]::Equals([string]$Service.StartName,'LocalSystem',[StringComparison]::OrdinalIgnoreCase)){return $false}
    $expected=Get-ExpectedRunHubServicePath $Root
    $actual=([string]$Service.PathName).Trim()
    if([string]::Equals($actual,$expected,[StringComparison]::OrdinalIgnoreCase)){return $true}
    $launcher=Join-Path (Normalize-Root $Root) 'launcher\RunHubLauncher.exe'
    return ($launcher -notmatch '\s' -and [string]::Equals($actual,($launcher+' --service'),[StringComparison]::OrdinalIgnoreCase))
}
function Get-ServicePlanEntry([string]$Name,[string]$Root,[switch]$ValidateRunHubPath){
    $service=Get-RunHubServiceRecord $Name
    $exists=$null -ne $service
    $owned=if(-not $exists){$true}elseif($ValidateRunHubPath){Test-OwnedRunHubService $service $Name $Root}else{$true}
    [ordered]@{
        name=$Name
        exists=$exists
        state=if($exists){[string]$service.State}else{''}
        startName=if($exists){[string]$service.StartName}else{''}
        pathName=if($exists){[string]$service.PathName}else{''}
        owned=$owned
        ownershipPolicy=if($ValidateRunHubPath){'exact RunHub launcher path + LocalSystem'}else{'exact product service name'}
    }
}
function Remove-RunHubService([string]$Name,[string]$ExpectedRunHubRoot,[switch]$ValidateRunHubPath){
    $service=Get-RunHubServiceRecord $Name
    if($null -eq $service){return $false}
    if($ValidateRunHubPath -and -not (Test-OwnedRunHubService $service $Name $ExpectedRunHubRoot)){
        throw "UNOWNED_RUNHUB_SERVICE_REFUSED: $Name"
    }
    if([string]$service.State -ne 'Stopped'){
        Stop-Service -Name $Name -Force -ErrorAction Stop | Out-Null
        $stopDeadline=(Get-Date).AddSeconds(15)
        do{
            $service=Get-RunHubServiceRecord $Name
            if($null -eq $service){return $true}
            if([string]$service.State -eq 'Stopped'){break}
            Start-Sleep -Milliseconds 150
        }while((Get-Date) -lt $stopDeadline)
        if($null -eq $service){return $true}
        if([string]$service.State -ne 'Stopped'){throw "RUNHUB_SERVICE_STOP_FAILED: $Name"}
    }
    $sc=Join-Path $env:WINDIR 'System32\sc.exe'
    if(-not(Test-Path -LiteralPath $sc -PathType Leaf)){throw "SC_EXE_UNAVAILABLE: $sc"}
    & $sc delete $Name | Out-Null
    $deleteExit=$LASTEXITCODE
    if($deleteExit -ne 0 -and $deleteExit -ne 1072){
        if($null -eq (Get-RunHubServiceRecord $Name)){return $true}
        throw "RUNHUB_SERVICE_DELETE_FAILED: $Name (exit $deleteExit)"
    }
    $deleteDeadline=(Get-Date).AddSeconds(15)
    do{
        if($null -eq (Get-RunHubServiceRecord $Name)){return $true}
        Start-Sleep -Milliseconds 150
    }while((Get-Date) -lt $deleteDeadline)
    throw "RUNHUB_SERVICE_REMAINS: $Name"
}
# The Setup removal scope is deliberately limited to product code. Do not follow junctions.
function Assert-NoUninstallReparsePoint([string]$Path){
    if(-not(Test-Path -LiteralPath $Path)){return}
    $item=Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if(($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw "UNINSTALL_REPARSE_POINT: $Path"}
    $ancestor=if($item.PSIsContainer){$item.Parent}else{$item.Directory}
    while($null -ne $ancestor){
        if(($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw "UNINSTALL_REPARSE_POINT: $($ancestor.FullName)"}
        $ancestor=$ancestor.Parent
    }
    if(-not $item.PSIsContainer){return}
    $pending=[Collections.Generic.Stack[string]]::new()
    $pending.Push($item.FullName)
    while($pending.Count -gt 0){
        foreach($child in [IO.Directory]::EnumerateFileSystemEntries($pending.Pop())){
            $attributes=[IO.File]::GetAttributes($child)
            if(($attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw "UNINSTALL_REPARSE_POINT: $child"}
            if(($attributes -band [IO.FileAttributes]::Directory) -ne 0){$pending.Push($child)}
        }
    }
}
function Test-SetupOwnedProcess($Process,[string[]]$CodeRoots){
    foreach($root in $CodeRoots){
        if(Test-PathUnderRoot ([string]$Process.ExecutablePath) $root){return $true}
    }
    return $false
}
function Test-OwnedSuperWorkerShortcut([string]$Path,[string]$LauncherPath){
    if(-not (Test-Path -LiteralPath $Path -PathType Leaf)){return $false}
    if((Get-Item -LiteralPath $Path -Force).Attributes -band [IO.FileAttributes]::ReparsePoint){return $false}
    $launcherRoot=Split-Path -Parent $LauncherPath
    $startCommandPath=Join-Path $launcherRoot 'Start-SuperWorker.cmd'
    $shell=New-Object -ComObject WScript.Shell
    $link=$shell.CreateShortcut($Path)
    $legacyLauncher=$link.TargetPath -ieq $LauncherPath -and ($link.Arguments -ceq '--viewer' -or $link.Arguments -ceq '')
    $managedCommand=(Test-Path -LiteralPath $startCommandPath -PathType Leaf) -and $link.TargetPath -ieq $startCommandPath -and $link.Arguments -ceq ''
    return ($legacyLauncher -or $managedCommand)
}
function Get-SetupUninstallPlan {
    $runRoot=Normalize-Root $RunHubRoot
    $browserRoot=Normalize-Root $UserBrowserRoot
    $modelRoot=Normalize-Root $ModelBrowserRoot
    $networkRoot=Normalize-Root $NetworkTransportRoot
    $parent=Split-Path -Parent $runRoot
    $volume=[IO.Path]::GetPathRoot($runRoot)
    $windows=Normalize-Root ([Environment]::GetFolderPath('Windows'))
    $expectedModelRoot=Normalize-Root (Join-Path $parent 'ModelBrowser')
    $expectedNetworkRoot=Normalize-Root (Join-Path (Join-Path ([Environment]::GetFolderPath('CommonApplicationData')) 'DesktopCommander') 'NetworkTransport')
    if($RunHubServiceName -cne 'DesktopCommander-SuperWorker' -or
        [string]::IsNullOrWhiteSpace($parent) -or $runRoot -ieq $volume.TrimEnd('\\') -or
        $runRoot.StartsWith('\\\\') -or
        $runRoot -ieq $windows -or $runRoot.StartsWith(($windows+'\\'),[StringComparison]::OrdinalIgnoreCase) -or
        $browserRoot -ine (Join-Path $parent 'UserBrowser') -or $modelRoot -ine $expectedModelRoot){throw 'UNINSTALL_UNSAFE_SETUP_TARGET'}
    if(-not $PlanOnly -and $networkRoot -ine $expectedNetworkRoot){throw 'UNINSTALL_NONCANONICAL_NETWORK_TRANSPORT_TARGET'}
    $ancestor=Get-Item -LiteralPath $parent -Force -ErrorAction Stop
    while($null -ne $ancestor){
        if(($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0){throw "UNINSTALL_REPARSE_POINT: $($ancestor.FullName)"}
        $ancestor=$ancestor.Parent
    }
    $launcher=Join-Path $runRoot 'launcher'
    $versions=Join-Path $runRoot 'versions'
    $current=Join-Path $runRoot 'current.json'
    $previous=Join-Path $runRoot 'previous.json'
    $hostRoot=Join-Path $browserRoot 'host'
    $extension=Join-Path $browserRoot 'extension'
    $browserMarker=Join-Path $browserRoot 'USER_BROWSER_RUNTIME.json'
    $roots=@()
    $service=Get-ServicePlanEntry -Name $RunHubServiceName -Root $runRoot -ValidateRunHubPath
    if(-not $service.owned){throw "UNOWNED_RUNHUB_SERVICE_REFUSED: $RunHubServiceName"}
    if($service.exists -or (Test-Path -LiteralPath $launcher) -or (Test-Path -LiteralPath $versions) -or (Test-Path -LiteralPath $current) -or (Test-Path -LiteralPath $previous)){
        if(-not(Test-Path -LiteralPath (Join-Path $launcher 'RunHubLauncher.exe') -PathType Leaf) -or -not(Test-Path -LiteralPath $current -PathType Leaf)){throw 'UNINSTALL_RUNHUB_OWNERSHIP_UNVERIFIED: repair the installation first'}
        $pointer=Get-Content -LiteralPath $current -Raw|ConvertFrom-Json
        $version=Normalize-Root ([string]$pointer.versionPath)
        if((Split-Path -Parent $version) -ine $versions){throw 'UNINSTALL_RUNHUB_POINTER_OUTSIDE_VERSIONS'}
        $marker=Get-Content -LiteralPath (Join-Path $version 'superworker-build.json') -Raw|ConvertFrom-Json
        if($marker.product -cne 'SuperWorker'){throw 'UNINSTALL_RUNHUB_PRODUCT_MISMATCH'}
        $roots+=$runRoot
    }
    if(Test-Path -LiteralPath $browserRoot){
        if(-not(Test-Path -LiteralPath (Join-Path $hostRoot 'UserBrowserNativeHost.exe') -PathType Leaf) -or -not(Test-Path -LiteralPath $browserMarker -PathType Leaf)){throw 'UNINSTALL_USER_BROWSER_OWNERSHIP_UNVERIFIED'}
        $metadata=Get-Content -LiteralPath $browserMarker -Raw|ConvertFrom-Json
        if($metadata.schemaVersion -ne 1){throw 'UNINSTALL_USER_BROWSER_PRODUCT_MISMATCH'}
        $roots+=$browserRoot
    }
    if(Test-Path -LiteralPath $modelRoot){$roots+=$modelRoot}
    if(Test-Path -LiteralPath $networkRoot){$roots+=$networkRoot}
    $desktop=[Environment]::GetFolderPath('CommonDesktopDirectory')
    if($roots -contains $runRoot -and -not [string]::IsNullOrWhiteSpace($desktop)){
        $shortcut=Join-Path $desktop 'SuperWorker.lnk'
        if(Test-OwnedSuperWorkerShortcut $shortcut (Join-Path $launcher 'RunHubLauncher.exe')){$roots+=$shortcut}
    }
    $networkService=Get-ServicePlanEntry -Name 'DesktopCommander-NetworkTransport' -Root $runRoot
    if($networkService.exists){
        $actualNetworkPath=[string]$networkService.pathName
        $matched=[regex]::Match($actualNetworkPath,'^\s*"?(?<exe>[A-Za-z]:\\[^"]+?\\network-transport-payload\\NetworkTransport\.exe)"?\s+--root\s+')
        $normalizedNetworkPath=$actualNetworkPath.Replace('"','')
        $ownsNetworkRoot=$normalizedNetworkPath.IndexOf('--root '+$networkRoot+' ',[StringComparison]::OrdinalIgnoreCase) -ge 0
        $ownsRunHubRoot=$normalizedNetworkPath.IndexOf('--runhub-root '+$runRoot+' ',[StringComparison]::OrdinalIgnoreCase) -ge 0
        if($networkService.startName -ne 'LocalSystem' -or -not $matched.Success -or -not(Test-PathUnderRoot $matched.Groups['exe'].Value $versions) -or
            -not $ownsNetworkRoot -or -not $ownsRunHubRoot){
            throw 'UNOWNED_NETWORK_TRANSPORT_SERVICE_REFUSED'
        }
    }
    $services=@($service,$networkService)
    $roots=@($roots|Sort-Object -Unique)
    $dataRoots=@($roots|Where-Object{$_ -in @($runRoot,$modelRoot,$browserRoot,$networkRoot)}|Sort-Object -Unique)
    foreach($root in $roots){Assert-NoUninstallReparsePoint $root}
    $codeRoots=@($launcher,$versions,$hostRoot)
    $tasks=@(Get-ScheduledTask -TaskName 'DesktopCommander-RunHub' -TaskPath '\' -ErrorAction SilentlyContinue | Where-Object {
        @($_.Actions).Count -gt 0 -and @($_.Actions|Where-Object{-not(Test-PathUnderRoot ([string]$_.Execute) $runRoot)}).Count -eq 0
    }|Select-Object -ExpandProperty TaskName)
    $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    $nativeManifest=Join-Path $hostRoot 'native-host.json'
    $keys=@(Get-UserBrowserRegistryKeys|Where-Object {
        if($_.sid -ne $sid){return $false}
        $keyPath='Registry::'+[string]$_.key
        (Test-Path -LiteralPath $keyPath) -and ((Get-Item -LiteralPath $keyPath).GetValue('') -ieq $nativeManifest)
    })
    $scope=[ordered]@{roots=$roots;dataRoots=$dataRoots;services=@($services|ForEach-Object{[ordered]@{name=$_.name;path=$_.pathName}});tasks=@($tasks|Sort-Object);keys=@($keys|ForEach-Object{$_.key}|Sort-Object)}
    $sha=[Security.Cryptography.SHA256]::Create()
    try{$hash=([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($scope|ConvertTo-Json -Depth 5 -Compress))))).Replace('-','').ToLowerInvariant()}finally{$sha.Dispose()}
    [ordered]@{
        mode=if($PlanOnly){'plan'}else{'execute'}
        confirmedComputerName=$ConfirmComputerName
        roots=$roots
        dataRoots=$dataRoots
        scopeHash=$hash
        userBrowserRoot=$browserRoot
        nativeHostProcess=[ordered]@{name=$UserBrowserNativeHostName;executablePath=(Join-Path $hostRoot $UserBrowserNativeHostName)}
        nativeMessagingKeys=$keys
        browserProfilePolicy='preserve'
        userDataPolicy='delete'
        manualExtensionCleanup=[ordered]@{optional=$true;action='manual';browsers=@('Chrome','Microsoft Edge','Vivaldi');instruction='Browser profile data is preserved. Remove an orphaned unpacked extension manually if needed.'}
        scheduledTasks=$tasks
        services=$services
        processes=@(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {Test-SetupOwnedProcess $_ $codeRoots}|ForEach-Object {[ordered]@{pid=[int]$_.ProcessId;name=[string]$_.Name}})
    }
}

$plan=Get-SetupUninstallPlan
if($PlanOnly){$plan|ConvertTo-Json -Depth 8;exit 0}
if(-not(Is-Administrator)){throw 'ADMINISTRATOR_REQUIRED'}
if($ApprovedPlanHash -notmatch '^[a-fA-F0-9]{64}$' -or $ApprovedPlanHash -ine $plan.scopeHash){throw 'UNINSTALL_SCOPE_CHANGED_OR_UNAPPROVED'}
$runRoot=Normalize-Root $RunHubRoot
$browserRoot=Normalize-Root $UserBrowserRoot
foreach($taskName in @($plan.scheduledTasks)){
    $task=Get-ScheduledTask -TaskName $taskName -TaskPath '\' -ErrorAction Stop
    if(@($task.Actions).Count -eq 0 -or @($task.Actions|Where-Object{-not(Test-PathUnderRoot ([string]$_.Execute) $runRoot)}).Count -gt 0){throw 'UNOWNED_TASK_REFUSED'}
    Unregister-ScheduledTask -TaskName $taskName -TaskPath '\' -Confirm:$false -ErrorAction Stop
}
$removedServices=@();$alreadyAbsentServices=@()
if(Remove-RunHubService -Name $RunHubServiceName -ExpectedRunHubRoot $RunHubRoot -ValidateRunHubPath){$removedServices+=$RunHubServiceName}else{$alreadyAbsentServices+=$RunHubServiceName}
if(@($plan.services|Where-Object{$_.name -eq 'DesktopCommander-NetworkTransport' -and $_.exists}).Count -gt 0){
    $networkServiceNow=Get-RunHubServiceRecord 'DesktopCommander-NetworkTransport'
    if($null -ne $networkServiceNow){
        $currentNetworkPath=[string]$networkServiceNow.PathName
        $expectedNetwork=@($plan.services|Where-Object{$_.name -eq 'DesktopCommander-NetworkTransport'})[0]
        if($currentNetworkPath -cne [string]$expectedNetwork.pathName -or $networkServiceNow.StartName -ne 'LocalSystem'){
            throw 'NETWORK_SERVICE_CHANGED_SINCE_APPROVED_PLAN'
        }
        if(Remove-RunHubService -Name 'DesktopCommander-NetworkTransport' -ExpectedRunHubRoot $RunHubRoot){
            $removedServices+='DesktopCommander-NetworkTransport'
        }
    }
}
$codeRoots=@((Join-Path $runRoot 'launcher'),(Join-Path $runRoot 'versions'),(Join-Path $browserRoot 'host'))
foreach($proc in Get-CimInstance Win32_Process -ErrorAction SilentlyContinue){
    if([int]$proc.ProcessId -eq $PID){continue}
    if(Test-SetupOwnedProcess $proc $codeRoots){Stop-Process -Id ([int]$proc.ProcessId) -Force -ErrorAction Stop}
}
$removedNativeMessagingKeys=@()
foreach($entry in @($plan.nativeMessagingKeys)){
    $keyPath='Registry::'+[string]$entry.key
    if(Test-Path -LiteralPath $keyPath){
        if((Get-Item -LiteralPath $keyPath).GetValue('') -ine (Join-Path $browserRoot 'host\native-host.json')){throw 'UNOWNED_REGISTRY_VALUE_REFUSED'}
        Remove-Item -LiteralPath $keyPath -Recurse -Force -ErrorAction Stop
        $removedNativeMessagingKeys+=$entry.key
    }
}
$removedRoots=@();$alreadyAbsentRoots=@()
foreach($root in @($plan.roots|Sort-Object @{Expression={if([IO.Path]::GetExtension($_) -ieq '.lnk'){0}else{1}}})){
    if(Test-Path -LiteralPath $root){
        Assert-NoUninstallReparsePoint $root
        if([IO.Path]::GetExtension($root) -ieq '.lnk'){
            if(-not(Test-OwnedSuperWorkerShortcut $root (Join-Path $runRoot 'launcher\RunHubLauncher.exe'))){throw 'UNOWNED_DESKTOP_SHORTCUT_REFUSED'}
            Remove-Item -LiteralPath $root -Force -ErrorAction Stop
        }else{
            Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction Stop
        }
        if(Test-Path -LiteralPath $root){throw "UNINSTALL_ROOT_REMAINS: $root"}
        $removedRoots+=$root
    }else{$alreadyAbsentRoots+=$root}
}
[ordered]@{state='complete';result='PASS';removedRoots=$removedRoots;alreadyAbsentRoots=$alreadyAbsentRoots;removedServices=$removedServices;alreadyAbsentServices=$alreadyAbsentServices;removedNativeMessagingKeys=$removedNativeMessagingKeys;removedDataRoots=@($removedRoots|Where-Object{$_ -in @($plan.dataRoots)});browserProfilesPreserved=$true;manualExtensionCleanup=$plan.manualExtensionCleanup}|ConvertTo-Json -Depth 8 -Compress
