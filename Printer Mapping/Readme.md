# Map or replace shared printers

Choose **one matching pair** per Intune package. Replace the example UNC paths in both files before deployment.

| Goal | Detection | Remediation | Settings |
| --- | --- | --- | --- |
| Add missing connections | [Detect](PrinterMapping_Detection.ps1) | [Map](PrinterMapping_Remediation.ps1) | Match `$PrintersExpected` in detection to `$PrintersToMap` in remediation |
| Retire old queues and add replacements | [Detect](ReplacingOLDPrinter-Detection.ps1) | [Replace](ReplacingOLDPrinter-Remediation.ps1) | Keep `$OldPrinters` and `$NewPrinters` identical across the pair |

## Pilot

1. Verify the PrintManagement module, Print Spooler, print server access, driver availability and permissions as the test user. Record existing connections and the default printer.
2. For replacement, confirm the new queue works before retiring the old one. The script can remove old connections before a new installation succeeds. Avoid conflicting assignments that map the old queue again.
3. Create a [Remediations pair](../Readme.md#deploy-a-pilot) with logged-on credentials set to **Yes**. Detection exits 1 when a required queue is missing or a designated old queue remains.
4. Run `Get-Printer | Select-Object Name, ShareName, DriverName` as the user. Print a test page and check the default printer. Rerun detection after the change.

## Troubleshooting

| Pair | Log folder for the signed-in user | File prefixes |
| --- | --- | --- |
| Map | `%LOCALAPPDATA%\Microsoft\PrinterLogs` | Detection, Remediation |
| Replace | `%TEMP%\PrinterLogs` | PrinterDetection, PrinterRemediation |

If a connection fails after retries, inspect the PrintService Admin event log and test the UNC path in the same session. To roll back, stop the package, reconnect the original queues if still available and restore the user's default printer.

**Author** · Burhan Vejalpurwala · Version 2.0
