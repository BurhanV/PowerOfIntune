# Microsoft 365 Apps Click-to-Run updates

[OfficePatching_Detection.ps1](OfficePatching_Detection.ps1) compares the local Office installation with update policy. [OfficePatching_Remediation.ps1](OfficePatching_Remediation.ps1) can change the local channel configuration, restart services and request an update.

> **Save work first.** The update command includes `forceappshutdown="true"`. Open Office applications may close and unsaved changes may be lost. Schedule a pilot during a maintenance window.

## Check your configuration

- Review `UpdateTargetVersion` and `updatebranch` under `HKLM\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate`. The target comes from policy. Resolve missing or invalid values at the policy source.
- Both scripts assume `Deferred` and an Office CDN URL ending in `7ffbc6bf-bc32-4f92-8982-f9dd17fd3114`. Compare these with the intended channel before assigning the package. If adapting it, align `$ExpectedBranch` in both scripts, `$ExpectedChannelURL` in detection and `$desiredCDN` in remediation.
- Record `CDNBaseUrl`, `UpdateChannel`, `UpdatesEnabled` and `VersionToReport` under `HKLM\SOFTWARE\Microsoft\Office\ClickToRun\Configuration`. Check which management service controls Office updates.

## Pilot and monitor

1. Run detection alone on a test installation. Review the policy, installed build, Click-to-Run binaries, task and network checks in its log.
2. When ready, use a [Remediations pair](../Readme.md#deploy-a-pilot) running as SYSTEM in 64-bit PowerShell. Detection exits 1 when it reports issues.
3. Remediation can rewrite the channel values, enable updates, start **Office Automatic Updates 2.0** and restart **ClickToRunSvc** and **BITS**. These actions can interrupt other transfers. The update path uses OfficeC2RClient and can wait 15 minutes before checking again.
4. Inspect the latest logs. The scripts clean up matching logs older than two days.

   ```powershell
   Get-ChildItem 'C:\ProgramData\Scripts' -Filter 'OfficePatching-*.log' |
       Sort-Object LastWriteTime -Descending |
       Select-Object -First 6 Name, LastWriteTime
   Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration' |
       Select-Object VersionToReport, UpdateChannel, CDNBaseUrl, UpdatesEnabled
   ```

5. Compare the resulting build with your approved target and rerun detection. Remediation can exit 0 even when the build remains behind. If the channel changes unexpectedly, stop assignments and restore the approved policy. Restoring registry values alone does not roll back a build.

[Microsoft 365 Apps update channels](https://learn.microsoft.com/en-us/microsoft-365-apps/updates/overview-update-channels)

**Author** · Burhan Vejalpurwala · Version 1.0 · March 2026
