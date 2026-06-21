#requires -Version 5.1
<#
Created by Dewald Pretorius.
Guarded local repair companion for Microsoft Loop.
#>
[CmdletBinding()]
param(
    [ValidateSet('Diagnose','ResetCache','ResetAppPackage','FlushDns')]
    [string]$Action='Diagnose',
    [switch]$DryRun,
    [switch]$Yes,
    [string]$OutputPath=(Join-Path ([Environment]::GetFolderPath('Desktop')) 'Microsoft_Loop_Repair')
)
$ErrorActionPreference='Stop'
$ExitCancelled=4;$ExitAction=5;$ExitVerify=6
$Processes=@('msedgewebview2','ms-teams')
$CachePaths=@("$env:LOCALAPPDATA\Packages\MicrosoftCorporationII.MicrosoftLoop_8wekyb3d8bbwe\LocalCache")
$Endpoints=@('loop.cloud.microsoft','login.microsoftonline.com','graph.microsoft.com')
New-Item -ItemType Directory -Path $OutputPath -Force|Out-Null
$Stamp=Get-Date -Format 'yyyyMMdd_HHmmss'
$LogPath=Join-Path $OutputPath "Repair_$Stamp.log"
function Write-RepairLog([string]$Message){$Line='{0:u} {1}' -f (Get-Date),$Message;Write-Host $Line;Add-Content -LiteralPath $LogPath -Value $Line}
function Confirm-Repair([string]$Message){if($Yes){return $true};return ((Read-Host "$Message [y/N]") -match '^(?i)y(es)?$')}
$State=[ordered]@{
    Tool='Microsoft Loop';Action=$Action;Generated=(Get-Date)
    Processes=@($Processes|ForEach-Object{Get-Process -Name $_ -ErrorAction SilentlyContinue|Select-Object Name,Id,Path})
    Caches=@($CachePaths|ForEach-Object{[pscustomobject]@{Path=$_;Exists=(Test-Path -LiteralPath $_)}})
    Endpoints=@($Endpoints|ForEach-Object{[pscustomobject]@{Host=$_;DNS=[bool](Resolve-DnsName $_ -ErrorAction SilentlyContinue);HTTPS443=(Test-NetConnection $_ -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue)}})
}
$State|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $OutputPath "PreRepair_$Stamp.json") -Encoding UTF8
if($Action -eq 'Diagnose'){Write-RepairLog '[COMPLETE] Read-only snapshot saved.';exit 0}
if($DryRun){Write-RepairLog "[DRY-RUN] Would perform $Action.";exit 0}
if(-not(Confirm-Repair "Perform $Action for Microsoft Loop?")){Write-RepairLog '[CANCELLED] No changes were made.';exit $ExitCancelled}
try{
    if($Action -eq 'ResetCache'){
        foreach($ProcessName in $Processes){Get-Process -Name $ProcessName -ErrorAction SilentlyContinue|Stop-Process -Force}
        foreach($CachePath in $CachePaths){if(Test-Path -LiteralPath $CachePath){$Backup="$CachePath.backup-$Stamp";Move-Item -LiteralPath $CachePath -Destination $Backup -Force;New-Item -ItemType Directory -Path $CachePath -Force|Out-Null;Write-RepairLog "[BACKUP] $Backup"}}
    }
    elseif($Action -eq 'ResetAppPackage'){
        $Package=Get-AppxPackage|Where-Object Name -Like '*MicrosoftLoop*'|Select-Object -First 1
        if(-not $Package){throw 'Microsoft Loop package was not found.'}
        $Package|Select-Object Name,PackageFullName,InstallLocation|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $OutputPath "Package_$Stamp.json")
        if(Get-Command Reset-AppxPackage -ErrorAction SilentlyContinue){$Package|Reset-AppxPackage}
        else{Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $Package.InstallLocation 'AppXManifest.xml')}
    }
    elseif($Action -eq 'FlushDns'){Clear-DnsClientCache}
}catch{Write-RepairLog "[FAILED] $($_.Exception.Message)";exit $ExitAction}
if($Action -eq 'ResetCache' -and @($CachePaths|Where-Object{-not(Test-Path -LiteralPath $_)}).Count -gt 0){Write-RepairLog '[VERIFY-FAILED] Cache recreation failed.';exit $ExitVerify}
Write-RepairLog '[COMPLETE] Repair action and verification completed.'
exit 0
