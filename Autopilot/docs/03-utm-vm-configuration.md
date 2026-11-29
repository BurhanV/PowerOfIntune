# 03 — UTM Virtual Machine Configuration

## 1. Obtain UTM and installation media

Download [UTM](https://getutm.app/) and obtain Windows 11 ARM64 installation media. The UTM guide recommends CrystalFetch as an option for obtaining Windows builds from Microsoft. Ensure the edition is licensed and supports Entra join and Autopilot. The lab used Windows 11 Enterprise.

Select **Create → Virtualize** in UTM. Unlike emulation, virtualization uses the host's native processor architecture; for this Apple Silicon lab that is ARM64.

![Figure 3.1 — Select virtualization](../screenshots/02-utm-vm-configuration/01-Virtualize.png)

*Figure 3.1 — Select virtualization.*


## 2. Select Windows and the installation ISO

Choose Windows, enable the Windows installation option, browse to the ARM64 ISO and select Install drivers and SPICE tools. These guest components provide integration features and applicable device drivers.

![Figure 3.2 — Windows guest template](../screenshots/02-utm-vm-configuration/02-Windows.png)

*Figure 3.2 — Windows guest template.*


![Figure 3.3 — ISO and guest tools selection](../screenshots/02-utm-vm-configuration/03-BootableMedia.png)

*Figure 3.3 — ISO and guest tools selection.*


## 3. Allocate compute and disk

| Resource | Observed in lab | Recommended for a fresh lab |
|---|---|---|
| RAM | 4096 MiB | At least 4 GB; more if host capacity permits |
| CPU | UTM default | At least two virtual cores; size to host resources |
| Storage | 40 GiB configured | At least 64 GB, preferably 80 GB or more |
| Engine | QEMU with virtualization | QEMU ARM64 virtualization |

The 40 GiB disk was sufficient for the captured run but is below the published Windows 11 storage minimum. Do not treat this as a supported sizing recommendation. The UTM summary shows a different storage readout (4.86 GB); the wizard's storage setting and Windows Setup's disk list show the configured 40 GiB. The meaning of that summary value was not independently verified.

![Figure 3.4 — Guest memory and default CPU settings](../screenshots/02-utm-vm-configuration/04-RAM.png)

*Figure 3.4 — Guest memory and default CPU settings.*


![Figure 3.5 — Observed 40 GiB disk selection](../screenshots/02-utm-vm-configuration/05-HDD.png)

*Figure 3.5 — Observed 40 GiB disk selection.*


Name the VM, enable **Open VM Settings**, and save.

![Figure 3.6 — UTM ARM64 VM summary](../screenshots/02-utm-vm-configuration/06-Summary.png)

*Figure 3.6 — UTM ARM64 VM summary.*


## 4. Assign a unique virtual serial number

Before the first boot, open VM Settings → QEMU → Arguments. In this M1 lab a custom SMBIOS serial was configured manually. Add two separate argument entries:

```text
-smbios
type=1,serial=LABUTM001
```

Use your own unique synthetic lab serial; `LABUTM001` is an example, not the actual serial. Do not reuse a real or previously registered device identity. This is a lab-specific QEMU customization, not a general requirement for all Apple Silicon hosts. The serial alone is not the Autopilot hardware hash. Keep the virtual hardware identity stable after registration.

![Figure 3.7 — QEMU SMBIOS serial override (identifier redacted)](../screenshots/02-utm-vm-configuration/07-AssignSerialNumber.png)

*Figure 3.7 — QEMU SMBIOS serial override (identifier redacted).*


## 5. Enable virtual TPM and verify network

In VM Settings → QEMU, the lab has **UEFI Boot**, **TPM 2.0 Device** and **Use Hypervisor** enabled.

![Figure 3.8 — QEMU UEFI and virtual TPM settings](../screenshots/02-utm-vm-configuration/08-EnableTPM.png)

*Figure 3.8 — QEMU UEFI and virtual TPM settings.*


A TPM (Trusted Platform Module) supports security operations such as protected key storage. Virtual TPM is useful for a lab, but it does not make physical TPM attestation-dependent Autopilot modes supported in VMs.

The lab used a simple network configuration; the exact UTM network mode was not captured. Ensure the guest has internet connectivity and can reach Microsoft identity, Autopilot, Intune and update services. Shared/NAT networking is a reasonable lab default when suitable.

## References

- [UTM Windows 11 installation](https://docs.getutm.app/guides/windows/)
- [UTM guest tools](https://docs.getutm.app/guest-support/windows/)
- [Windows 11 requirements](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-requirements)
- [Intune-managed virtual machines and limitations](https://learn.microsoft.com/en-us/intune/solutions/windows-virtual-machines)

---

[Previous: Tenant Preparation](02-tenant-preparation.md) · [Project overview](../README.md) · [Next: Windows Installation](04-windows-installation.md)
