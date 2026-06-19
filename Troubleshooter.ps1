#requires -Version 5.1
<# Created by Dewald Pretorius #>
param([string]$OutputPath)
if(-not $OutputPath){$OutputPath="$([Environment]::GetFolderPath('Desktop'))\Loop_Workspace_Reports"};New-Item $OutputPath -ItemType Directory -Force|Out-Null
$targets='loop.microsoft.com','login.microsoftonline.com','graph.microsoft.com';$results=foreach($t in $targets){[pscustomobject]@{Target=$t;DNS=[bool](Resolve-DnsName $t -ErrorAction SilentlyContinue);HTTPS443=(Test-NetConnection $t -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue)}}
@('MICROSOFT LOOP WORKSPACE TROUBLESHOOTER','Created by Dewald Pretorius',"Generated: $(Get-Date)",($results|Format-Table -AutoSize|Out-String -Width 220),'Guidance: verify licence, account, workspace permissions, component ownership, browser storage, sharing policy, and Microsoft 365 service health.')|Set-Content (Join-Path $OutputPath 'Report.txt') -Encoding UTF8