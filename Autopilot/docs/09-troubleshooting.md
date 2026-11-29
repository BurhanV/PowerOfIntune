# 09 — Troubleshooting and Diagnostic Runbook

This chapter contains a recommended troubleshooting workflow based on the implementation notes and Microsoft documentation. No failed ESP run, error-code capture or diagnostic archive was provided for this lab. The scenarios below are not presented as incidents that were reproduced or resolved.

## 1. Identify the failing stage

| Symptom | First checks |
|---|---|
| Import fails | Internet connectivity, script source and version, Graph authorization, correct tenant, duplicate registration or invalid hardware identity. |
| Device registered but profile pending | Dynamic group membership, group tag if used, deployment profile assignment and service processing time. |
| Generic OOBE rather than organizational branding | Correct Autopilot profile, hardware identity, internet connectivity and whether OOBE has retried profile discovery. |
| User authentication or join fails | User identity, Entra join permissions, device limit, authentication requirements and relevant sign-in logs. |
| MDM enrollment fails | Intune license and service plan, MDM user scope, applicable enrollment restrictions and MDM event logs. |
| ESP fails or times out | Blocking app assignment, ARM64 compatibility, dependencies, detection rules, network and provisioning diagnostics. |
| Device shows grace period | Compliance policy, per-setting results, grace period and last check-in. |

The installation screenshots also show a disk warning while using a 40 GiB disk. Its precise root cause was not recorded. For a fresh VM, use a disk meeting the Windows 11 minimum and inspect Setup's warning details before continuing.

## 2. Collect Autopilot and MDM diagnostics

If command prompt access is available during OOBE, press `Shift + F10` (or `Fn + Shift + F10` on the Mac keyboard). Run the following from an elevated Command Prompt:

```cmd
mdmdiagnosticstool.exe -area "DeviceEnrollment;DeviceProvisioning;Autopilot" -zip "C:\Users\Public\Documents\MDMDiagReport.zip"
```

The ZIP output is saved directly to the specified path; changing to a diagnostics folder is not necessary. The same command can be run in an elevated session after reaching the desktop. With diagnostic collection enabled in ESP, use the available diagnostics page or log collection option where appropriate.

## 3. Review relevant local artifacts

| Artifact | Purpose |
|---|---|
| `MDMDiagReport.html` (when generated) | Enrollment and management summary |
| `MDMDiagReport_RegistryDump.Reg` | Enrollment, policy and provisioning registry data |
| `Microsoft-Windows-ModernDeployment-Diagnostics-Provider/Autopilot` | Autopilot profile discovery and deployment events |
| `Microsoft-Windows-User Device Registration/Admin` | Entra device registration and join events |
| `Microsoft-Windows-DeviceManagement-Enterprise-Diagnostics-Provider/Admin` | MDM enrollment and policy processing events |
| `Microsoft-Windows-Provisioning-Diagnostics-Provider/Admin` | Provisioning and ESP-related events |
| `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs` | IME application/script logs, when the extension is installed |

Event Viewer paths are under Applications and Services Logs → Microsoft → Windows. The exact files in a diagnostic ZIP depend on the Windows version and collected areas.

For a stalled ESP, inspect the registry without modifying it:

```cmd
reg query "HKLM\SOFTWARE\Microsoft\Windows\Autopilot\EnrollmentStatusTracking" /s
```

Correlate timestamps with the failure and compare tracked app IDs against Intune app assignments. Do not treat any single event ID or registry value as proof of the root cause without its surrounding context.

## 4. Cloud-side correlation

Review the Intune Autopilot deployment report where available, the managed device's app and configuration status, the Autopilot device's assigned profile and the Entra device record. Check Entra sign-in logs for the relevant authentication event if sign-in failed.

Record the stage, exact error, timestamp, relevant diagnostic entries, hypothesis and verified remediation. Preserve the original evidence before resetting the device.

## 5. Security and reset considerations

- Do not publish raw diagnostic ZIP files, hardware hashes, tokens, recovery keys, certificates with private keys or unredacted device/user identifiers.
- Do not clone an already-enrolled VM to create a new enrolled endpoint; create a fresh virtual identity.
- Retire, wipe or deregister only the intended disposable lab device, following the documented deletion sequence if cleaning up records. Do not delete Entra or Autopilot objects arbitrarily to force a retry.
- Do not disable production security controls merely to bypass an ESP failure.

## References

- [Microsoft: Collect MDM logs](https://learn.microsoft.com/en-us/windows/client-management/mdm-collect-logs)
- [Microsoft: Troubleshoot ESP](https://learn.microsoft.com/en-us/troubleshoot/mem/intune/device-enrollment/understand-troubleshoot-esp)
- [Microsoft: Troubleshoot Entra device registration and Autopilot](https://learn.microsoft.com/en-us/troubleshoot/mem/intune/device-enrollment/azure-ad-device-registration-autopilot)
- [Microsoft: Autopilot troubleshooting FAQ](https://learn.microsoft.com/en-us/autopilot/troubleshooting-faq)
- [Microsoft: Intune virtual machine limitations](https://learn.microsoft.com/en-us/intune/solutions/windows-virtual-machines)

---

[Previous: Enrollment Validation](08-enrollment-validation.md) · [Project overview](../README.md)
