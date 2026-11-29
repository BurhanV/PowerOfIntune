# 08 — Enrollment Validation and Results

Registration, profile assignment, device join, management enrollment and compliance are different milestones. This stage validates the records that were captured after provisioning.

## 1. Verify the Intune managed device

Open Intune admin center → Devices → All devices → select the enrolled VM.

The original capture shows the generated `UTM-` device name (redacted in the published image), QEMU Virtual Machine model, corporate ownership, Intune management and a last check-in. The displayed compliance status is **In grace period**.

![Figure 8.1 — Intune managed device after provisioning](../screenshots/07-enrollment-validation/01-DeviceEnrolled.png)

*Figure 8.1 — Intune managed device after provisioning.*


This proves that a managed record exists and has checked in. In grace period should not be presented as a completed pass of all compliance requirements. Inspect the device's compliance policy and per-setting status to determine the relevant policy and deadline.

## 2. Verify the Microsoft Entra device

Open Microsoft Entra admin center → Devices → All devices → select the VM → Properties.

The captured record shows Enabled = Yes, Join type = Microsoft Entra joined, MDM = Microsoft Intune, Windows build `10.0.26100.4349`, and membership in `UTM-Autopilot`.

![Figure 8.2 — Enabled Microsoft Entra joined and Intune-managed device](../screenshots/07-enrollment-validation/02-EntraCheck.png)

*Figure 8.2 — Enabled Microsoft Entra joined and Intune-managed device.*


Entra also displays Compliant = Yes, whereas the separate Intune capture shows In grace period. These are different views and potentially different evaluation/reporting times. The reason for the discrepancy was not established; do not claim that all compliance requirements passed. Recheck both views and the underlying compliance reports after evaluation.

## 3. Recommended client-side checks (not captured in this run)

Run from an interactive Windows session:

```cmd
dsregcmd /status
```

| Field | Expected for this join |
|---|---|
| AzureAdJoined | YES |
| DomainJoined | NO |
| DeviceAuthStatus | SUCCESS, if present and the device can be validated |
| AzureAdPrt | YES for the signed-in Entra user under normal conditions; assess in user context |

The MDM URL fields indicate tenant enrollment configuration, not independent proof of successful device enrollment.

Open Windows Settings → Accounts → Access work or school → select the organization connection → Info (where available). Check management information and use Sync when necessary. Company Portal's Sync option is another way to request a management check-in if the app is installed. A sync does not guarantee that every policy or app applies immediately, and the lab did not measure sync latency.

Additional evidence worth collecting in a future iteration:

- `certlm.msc` — inspect relevant device identity and MDM certificates in Local Computer → Personal without exporting private keys.
- Task Scheduler → Microsoft → Windows → EnterpriseMgmt — look for enrollment-related tasks.
- `HKLM\SOFTWARE\Microsoft\Enrollments` — inspect enrollment-related records without changing them.
- Intune device reports — verify required application installation, configuration profiles and compliance per setting.
- Local user group membership — confirm standard-user behavior if required.

## Outcome

| Milestone | Evidence |
|---|---|
| Hardware identity registered | Successful import output |
| Autopilot deployment profile | Assigned |
| Organization-specific OOBE | Branded sign-in |
| ESP | Captured in progress; completion reported |
| Microsoft Entra join | Enabled, Microsoft Entra joined |
| Intune management | Corporate managed device and check-in |
| Final compliance and all app/policy results | Not independently established |

The lab demonstrates a successful cloud-side Windows Autopilot enrollment on a UTM-hosted ARM64 guest. Client-side artifacts and individual workload enforcement remain follow-up validation items.

## References

- [Microsoft: Windows enrollment guide](https://learn.microsoft.com/en-us/intune/device-enrollment/windows/guide)
- [Microsoft: Device registration and Autopilot troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/mem/intune/device-enrollment/azure-ad-device-registration-autopilot)

---

[Previous: Device Provisioning](07-device-provisioning.md) · [Project overview](../README.md) · [Next: Troubleshooting](09-troubleshooting.md)
