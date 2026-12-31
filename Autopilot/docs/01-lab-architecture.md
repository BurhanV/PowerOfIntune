# 01 — Lab Architecture and Enrollment Lifecycle

## Objective

Demonstrate the lifecycle of a cloud-native Windows endpoint, from virtual hardware to a Microsoft Entra joined, Intune-managed device. The Mac host itself is not being enrolled.

This uses classic Windows Autopilot, which relies on hardware-hash registration and an Autopilot deployment profile. It is not the separate Windows Autopilot device preparation workflow.

## Logical architecture

```mermaid
flowchart LR
    subgraph HOST["Apple MacBook M1 / macOS"]
        UTM["UTM / QEMU"] --> VM["Windows 11 Enterprise ARM64 VM"]
    end
    subgraph CLOUD["Microsoft cloud services"]
        AP["Windows Autopilot deployment service"]
        ID["Microsoft Entra ID"]
        MDM["Microsoft Intune"]
    end
    ADMIN["Lab administrator"] --> MDM
    MDM -->|"Registration and profile configuration"| AP
    ID -->|"Device group membership"| MDM
    VM -->|"Hardware identity / profile discovery"| AP
    AP -->|"OOBE configuration"| VM
    VM <-->|"Authentication and device join"| ID
    VM <-->|"MDM enrollment and policy / app management"| MDM
```

A standalone [Mermaid diagram source](../architecture/enrollment-flow.md) is also provided.

The diagram is a conceptual representation of the documented service relationships, not a packet trace of the lab.

## L100 — What each component does

| Component | Responsibility |
|---|---|
| UTM / QEMU | Presents virtual CPU, memory, storage, firmware and devices to Windows. |
| Windows Autopilot | Associates a known hardware identity with an organization and delivers deployment settings during OOBE (out-of-box experience). |
| Microsoft Entra ID | Authenticates the user and establishes the device identity. |
| Microsoft Intune | Enrolls and manages the endpoint using MDM (mobile device management) and applicable app delivery mechanisms. |
| ESP | Displays and, where configured, blocks access while tracked setup requirements are processed. |

## L200 — Deployment sequence

1. Prepare the tenant, eligible user, device group, profile and ESP.
2. Install Windows on the VM and stop at the first OOBE region screen.
3. Import the hardware hash into Autopilot using the authorized lab administrator.
4. Wait for the registered device to receive its assigned deployment profile.
5. Restart OOBE so that Windows can discover the profile.
6. Sign in with the intended enrollment user, complete Entra join and automatic Intune enrollment.
7. Allow ESP and updates to progress, then verify the device records.

## L300 — Three distinct records

| Record | Created / used when | What it proves |
|---|---|---|
| Autopilot registration | Hardware hash is imported and processed | Device is known to Autopilot; not proof of management. |
| Entra device object | Created during registration for identification, then used during the device join | Identity exists; check enabled state and join status to validate the completed join. |
| Intune managed device | MDM enrollment succeeds | A managed endpoint exists; separate check-in, compliance and app/policy status still matter. |

During OOBE Windows contacts the Autopilot deployment service (also referred to as the Device Deployment Service or DDS). The service provides deployment settings before the user's organizational sign-in. Entra handles authentication and device join; Intune supplies MDM configuration and management after enrollment. These are related but not identical control-plane operations. The hardware hash is not the same as the Entra device ID or the `[ZTDId]` physical-ID marker used in dynamic device groups.

The lab screenshots demonstrate these stages in the portals. [Client validation](08-enrollment-validation.md) also documents device identity and certificate inspection. The lab did not capture a full protocol trace or Windows event logs, so the sequence describes the expected workflow.

## References

- [Autopilot registration overview](https://learn.microsoft.com/en-us/autopilot/registration-overview)
- [User-driven mode](https://learn.microsoft.com/en-us/autopilot/user-driven)
- [Compare Autopilot and Autopilot device preparation](https://learn.microsoft.com/en-us/autopilot/device-preparation/compare)

---

[Project overview](../README.md) · [Next: Tenant Preparation](02-tenant-preparation.md)
