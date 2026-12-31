# Check Microsoft Store codec versions

[Detection](StoreApps_Detection.ps1) checks installed Raw Image, AV1, MPEG-2, HEVC and VP9 packages across users. Missing packages are skipped. The first installed package below its configured baseline triggers [remediation](StoreApps_Remediation.ps1).

## Configure and verify

1. Review the example versions in `$BaselineVersions` against your approved targets. Keep the package names aligned with `$CodecPackages` in remediation.
2. Create a [Remediations pair](../Readme.md#deploy-a-pilot) running as SYSTEM in 64-bit Windows PowerShell. Test on a device where Store updates are permitted.
3. Remediation requests a Store update scan through the MDM WMI bridge. The scan can affect other Store apps. The script waits 120 seconds by default and records the observed versions.
4. Check `StoreApps_Detection.log` and `StoreApps_Remediation.log` under `C:\Users\Public\Documents\IntuneStoreCodecLogs`. Rerun detection after updates finish. A scan request alone does not confirm an update.

If several versions of one package exist across profiles, inspect them individually. Removing the assignment stops future scheduled requests but does not downgrade installed applications.
