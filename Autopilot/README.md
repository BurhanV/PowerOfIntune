# Windows Autopilot on Apple Silicon | Microsoft Intune Lab

An end-to-end **classic Windows Autopilot, user-driven Microsoft Entra join** implementation on a Windows 11 ARM64 virtual machine running on an Apple MacBook M1 with UTM. This project records a completed lab run on 29 November 2026, from tenant preparation to cloud and client-side enrollment validation.

## What this project demonstrates

- Preparing Microsoft Entra ID identities, licensing, automatic MDM enrollment and deployment assignments.
- Provisioning a Windows ARM64 VM with QEMU, UEFI and a virtual TPM.
- Registering a device using its hardware hash and a community PowerShell script.
- Tracking the Autopilot profile assignment, organization-branded OOBE and Enrollment Status Page (ESP).
- Validating the resulting Microsoft Entra joined and Intune-managed device.
- Checking device identity, Primary Refresh Token state and certificates on the client.

## Lab environment

| Component | Configuration |
|---|---|
| Physical host | Apple MacBook M1 |
| Virtualization | UTM / QEMU, ARM64 hardware virtualization |
| Guest OS | Windows 11 Enterprise ARM64 (build 26100.4349 observed) |
| Guest memory | 4 GiB |
| Guest storage | 40 GiB in this run; use at least 64 GB for new labs, preferably 80 GB or more |
| Identity | Microsoft Entra ID |
| Management | Microsoft Intune |
| License | Microsoft 365 E5 (no Teams), inherited via group |
| Deployment | Classic Windows Autopilot, user-driven, Microsoft Entra joined |
| User account type | Standard |
| ESP blocking app | Company Portal |

## Deployment at a glance

```mermaid
flowchart TD
    A["Prepare tenant, groups, profile and ESP"] --> B["Create UTM Windows ARM64 VM"]
    B --> C["Install Windows and stop at OOBE"]
    C --> D["Collect hardware hash and register"]
    D --> E["Wait for Autopilot profile assignment"]
    E --> F["Restart and retrieve Autopilot profile"]
    F --> G["Organization sign-in / Entra join"]
    G --> H["Intune MDM enrollment and ESP"]
    H --> I["Validate Intune and Entra device records"]
```

## Documentation

[Enrollment flow](architecture/enrollment-flow.md) · [Script references](scripts/README.md) · [Screenshots](screenshots/README.md) · [All projects](../Readme.md)

| Stage | Implementation guide |
|---|---|
| 01 | [Lab architecture and enrollment lifecycle](docs/01-lab-architecture.md) |
| 02 | [Tenant preparation](docs/02-tenant-preparation.md) |
| 03 | [UTM virtual machine configuration](docs/03-utm-vm-configuration.md) |
| 04 | [Windows installation](docs/04-windows-installation.md) |
| 05 | [Autopilot registration and profile assignment](docs/05-autopilot-registration.md) |
| 06 | [Autopilot profile and ESP configuration reference](docs/06-autopilot-configuration.md) |
| 07 | [User-driven device provisioning](docs/07-device-provisioning.md) |
| 08 | [Enrollment validation and results](docs/08-enrollment-validation.md) |
| 09 | [Troubleshooting and diagnostic runbook](docs/09-troubleshooting.md) |

The deployment profile and ESP are configured during stage 02, before the VM is registered; stage 06 provides their detailed configuration reference.

## Implementation result

| Checkpoint | Result |
|---|---|
| Hardware hash registration | Successful |
| Autopilot deployment profile | Assigned |
| Organization-branded OOBE | Observed |
| ESP and Windows updates | Observed in progress; completion reported in lab notes |
| Intune device record | Present, corporate-owned, managed by Intune |
| Entra device record | Enabled, Microsoft Entra joined |
| Compliance | Intune showed In grace period; Entra showed Yes in a separate capture |
| Client-side diagnostic evidence | Collected |

The screenshots are from the lab and have been redacted. They do not establish that every required application, certificate or policy was successfully delivered, or that Conditional Access was tested.

### Client-Side Technical Validation

- Microsoft Entra device identity using `dsregcmd /status`.
- Primary Refresh Token (PRT) and SSO state inspection.
- Device identity and MDM enrollment certificate inspection.
- Correlation between cloud-side and client-side enrollment artifacts.

Detailed evidence and technical explanations are available in
[Enrollment Validation and Results](docs/08-enrollment-validation.md).

> **Lab boundary:** This is a functional UTM demonstration, not a statement of Microsoft production support for UTM. Virtual TPM does not make VM-based self-deploying or pre-provisioning Autopilot supported. The observed 40 GiB disk is below the published Windows 11 storage minimum. Do not reproduce that sizing in a new deployment.

## References

- [Microsoft: Windows Autopilot user-driven mode](https://learn.microsoft.com/en-us/autopilot/user-driven)
- [Microsoft: Manual device registration](https://learn.microsoft.com/en-us/autopilot/add-devices)
- [Microsoft: Intune-managed Windows VMs](https://learn.microsoft.com/en-us/intune/solutions/windows-virtual-machines)
- [UTM: Windows 11 setup guide](https://docs.getutm.app/guides/windows/)

[Start with the architecture →](docs/01-lab-architecture.md)
