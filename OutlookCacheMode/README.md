# Conditional cached mode for classic Outlook

[OutlookCacheMode.ps1](OutlookCacheMode.ps1) targets the signed-in Windows user when the **total capacity** of C: exceeds 128 GB. It skips devices at or below that capacity and sessions with no detected user. Both skips can return success.

## Pilot

1. Record existing values under `HKEY_USERS\<SID>\Software\Policies\Microsoft\Office\16.0\Outlook\Cached Mode`. Check for conflicting policies and available space for mailbox synchronization.
2. Run as a [Windows platform script](../Readme.md#deploy-a-pilot) using SYSTEM with the test user signed in. It writes DWORD values `UseCachedExchangeMode=1`, `SyncWindowSetting=3` and `SyncWindowSettingDays=90`. Verify the effective sync window in Outlook after restarting it.
3. Check `%ProgramData%\IntuneLogs\Outlook_CachedMode_Conditional.log`. The script saves a copy under `%ProgramData%\IntuneScripts\OutlookCachedMode.ps1` and registers **Intune-Outlook-CachedMode-Conditional** with a 15-minute logon delay.
4. Verify the next logon separately. The task runs with limited user privileges and may fail to rewrite the script or register the task again. One shared task name can also replace an earlier user's configuration.

## Rollback

Remove the assignment, unregister the named task, remove the saved script after confirming its path and restore the user's previous values. Remove only values that were absent before the pilot. Restart Outlook and check synchronization.
