# 06 — Autopilot Deployment Profile and Enrollment Status Page

These policies were configured during tenant preparation, before the device was registered. This chapter records their actual values rather than implying that they were created after registration.

## 1. Classic Windows Autopilot deployment profile

In Intune admin center, navigate to Devices → Windows → Windows enrollment → Deployment profiles. Create or review a Windows PC profile and assign it to the intended device group.

| Setting | Observed value |
|---|---|
| Profile name | BVW UTM Autopilot Standard |
| Convert all targeted devices to Autopilot | No |
| Device type | Windows PC |
| Deployment mode | User-Driven |
| Join type | Microsoft Entra joined |
| Language (Region) | English (India) |
| Automatically configure keyboard | Yes |
| Microsoft Software License Terms | Hide |
| Privacy settings | Hide |
| Hide change account options | Show |
| User account type | Standard |
| Allow pre-provisioned deployment | No |
| Apply device name template | Yes |
| Name template | `UTM-%SERIAL%` |
| Included group | UTM-Autopilot |

![Figure 6.1 — User-driven deployment profile and device-group assignment](../screenshots/01-tenant-preparation/06-AutopilotProfile.png)

*Figure 6.1 — User-driven deployment profile and device-group assignment.*


The naming template expands the device serial into the Windows computer name. Choose a short, unique serial so that the resulting name fits Windows computer-name constraints. Standard user prevents the profile from deliberately granting local administrator rights to the enrolling user.

The group uses the broad `[ZTDid]` membership rule described in [tenant preparation](02-tenant-preparation.md). For a production pilot, a dedicated group tag reduces unintended targeting.

## 2. Enrollment Status Page (ESP)

In Intune, navigate to Devices → Windows → Windows enrollment → Enrollment Status Page. Create or review the ESP profile and assign it to the intended group.

| Setting | Observed value |
|---|---|
| Name | UTM-ESP |
| Show app and profile configuration progress | Yes |
| Timeout | 60 minutes |
| Custom error message | Yes |
| Enable log collection and diagnostics page | Yes |
| Only show during OOBE provisioning | Yes |
| Install Windows updates | Yes |
| Block device use until required setup is complete | Yes |
| Allow reset on installation error | Yes |
| Allow device use on installation error | No |
| Only fail selected blocking apps in technician phase | Yes (configured; technician phase not used here) |
| Blocking required apps | Company Portal |
| Included group | UTM-Autopilot |

![Figure 6.2 — ESP settings and assignment](../screenshots/01-tenant-preparation/07-EnrollmentStatusPage.png)

*Figure 6.2 — ESP settings and assignment.*


ESP provides a visible setup experience and can block access based on tracked provisioning requirements. It does not guarantee that every Intune policy or application has arrived or that every compliance setting has evaluated.

Company Portal was selected as a blocking app. It must also be deployed as an appropriate required application to the target user or device. The app deployment assignment and installation status were not separately captured in this lab. ARM64 compatibility and the app's installation context must be considered for other blocking applications.

Keep the blocking list limited to applications that are essential before first use. Adding too many dependencies increases first-use time and the number of potential failure points.

## References

- [Microsoft: Configure Windows Autopilot profiles](https://learn.microsoft.com/en-us/autopilot/profiles)
- [Microsoft: Set up the Enrollment Status Page](https://learn.microsoft.com/en-us/intune/device-enrollment/windows/setup-status-page)

---

[Previous: Autopilot Registration](05-autopilot-registration.md) · [Project overview](../README.md) · [Next: Device Provisioning](07-device-provisioning.md)
