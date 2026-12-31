# Intune ODC log collection

Run [LogCollector-ODC-V1.ps1](./LogCollector-ODC-V1.ps1) on one Windows device when a support case requires Intune One Data Collector (ODC) logs. The detection script performs the entire collection. Leave the remediation field empty and the package unassigned.

**Allow 20–30 minutes after the script starts.** Verify the new ZIP on the endpoint before closing the request. The script saves files locally and does not upload them to Intune.

## Disclaimer

This script is provided "as is", without express or implied warranties. Use it at your own discretion and risk. Review the code, test it in a controlled environment before deployment, and protect the diagnostic data you collect. To the fullest extent permitted by applicable law, the author is not liable for any loss or damage arising from use of this script, including data loss, system damage, or service disruption.

## Create the package once

1. Download the PowerShell file from the link above using **Download raw file**. Keep its UTF-8 encoding.
2. In the [Intune admin center](https://intune.microsoft.com/), open **Devices → Manage devices → Scripts and remediations → Remediations → Create script package**.
3. Name the package **ODC Log Collection (On Demand)**. In the description, include the local output path and expected collection time.
4. On **Settings**, use the values below.

| Setting | Value |
| --- | --- |
| Detection script file | `LogCollector-ODC-V1.ps1` |
| Remediation script file | Leave empty |
| Run this script using the logged-on credentials | No (runs as SYSTEM) |
| Enforce script signature check | No for the unsigned file, if permitted by your policy. Otherwise sign it with a trusted certificate and select Yes. |
| Run script in 64-bit PowerShell | Yes on 64-bit Windows |

5. Choose the appropriate **Scope tags** for the support team. Under **Assignments**, leave all groups unassigned. Every detection run starts a collection, so avoid recurring assignments.
6. Select **Review + create → Create**. Validate the workflow on a test device first.

## Collect logs for a support case

1. Confirm the Windows device is online, has the Intune Management Extension installed and can reach Intune and Windows Push Notification Service. SYSTEM must be able to download the [collector](https://aka.ms/intunePS1) and [configuration](https://aka.ms/intuneXML), including their redirect destinations.
2. Open **Devices → All devices**, select the affected device and confirm its name or serial number.
3. On **Overview**, select **… → Run remediation (preview)**. If the action is visible on the toolbar, select it directly.
4. Select **ODC Log Collection (On Demand)** and click **Run remediation** once. Keep the device awake and online for 20–30 minutes. Repeated requests can overwrite each other.
5. Check the files below using authorized endpoint access. Retrieve the ZIP through your approved support channel and restrict access to the diagnostic data.

## Verify the result

Look in `C:\ProgramData\bvwmdm\AppLogs` for files with the device name and timestamp of this run.

| File | What to check |
| --- | --- |
| `ODC_<ComputerName>_<Timestamp>.zip` | Confirm the archive opens and contains diagnostic files. |
| `ODC_LogCollector_<ComputerName>_<Timestamp>.log` | Look for `ODC: collected ->` and confirm the destination matches the new ZIP. |

To list recent outputs on the device, run this in PowerShell.

```powershell
Get-ChildItem -LiteralPath 'C:\ProgramData\bvwmdm\AppLogs' -Filter 'ODC_*' -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 6 Name, Length, LastWriteTime
```

The script catches errors without explicitly returning a failure exit code. Intune status alone cannot confirm that a ZIP was created.

## Lab example

These screenshots show the checks for one Windows lab device. Device identifiers have been cropped or masked.

### 1. Check the Intune action

In **Device action status**, the **Run remediation** request shows **Complete**. Confirm the output separately on the endpoint.

![Intune Run remediation action with a Complete request status](screenshots/01-intune-status.png)

### 2. Find the ZIP and run log

Open `C:\ProgramData\bvwmdm\AppLogs`. This run produced a 29,129 KB ZIP and a 28 KB text log. Archive size varies by device.

![Windows File Explorer showing the timestamped ODC ZIP and run log](screenshots/02-local-output.png)

### 3. Inspect the archive and arrange transfer

Open the ZIP and check its `Intune` folder. This example contains command output, event logs, files and registry data.

![Intune archive containing Commands, EventLogs, Files and RegistryKeys](screenshots/03-archive-contents.png)

**The script automates collection only.** The ZIP stays on the endpoint. If IT has no approved remote retrieval method, ask the user to share the ZIP through an approved secure channel, provided they can access the folder. Keep diagnostic archives out of public repositories and issue reports.

## Troubleshooting and cleanup

- **Package missing** — Check scope tags, Remediations licensing, device visibility and the operator's **Remote tasks → Run remediation** and **Organization → Read** permissions.
- **No run log** — Check device connectivity and the Intune Management Extension. Review `HealthScripts.log` under `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`.
- **Run log but no ZIP** — Check the latest heartbeat, download errors, `ODC: ERROR` and `ODC: no output zip found`. The script's internal timeout is 60 minutes. Intune may stop execution earlier. Check for an active run before retrying.
- **Cleanup** — The script stops all running `msinfo32.exe` processes during teardown, which can interrupt another System Information session. It recursively removes `C:\ProgramData\bvwmdm\_odcwork`. Keep this folder dedicated to ODC and avoid overlapping collections.
- **Retention** — Each invocation checks for ODC outputs older than 20 days. Files can remain longer if the script is never run again. Follow your support policy for removal after retrieval.

## Microsoft Learn

- [Remediations prerequisites, detection-only packages and on-demand execution](https://learn.microsoft.com/en-us/intune/device-management/tools/deploy-remediations)
- [Run remediation device action](https://learn.microsoft.com/en-us/intune/device-management/actions/run-remediation)
