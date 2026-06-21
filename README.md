# Microsoft Loop Workspace Troubleshooter

PowerShell 5.1 diagnostics and guarded repair tooling created by **Dewald Pretorius**.

`Troubleshooter.ps1` collects the original Loop evidence. `Repair.ps1` adds read-only diagnosis, reversible local cache reset, AppX package reset/re-registration, and DNS-cache repair.

```powershell
.\Troubleshooter.ps1
.\Repair.ps1 -Action Diagnose
.\Repair.ps1 -Action ResetCache -DryRun
.\Repair.ps1 -Action ResetAppPackage -Yes
```

Cache repair stops Loop-related WebView2/Teams processes and moves existing data to timestamped `.backup-*` folders before recreating the cache. Package metadata and pre-repair state are exported before changes. Mutating actions require confirmation unless `-Yes` is supplied. Exit codes distinguish cancellation, action failure, and verification failure.

Source-reviewed for Windows PowerShell 5.1; not runtime-tested against every Windows or Microsoft Loop build.
