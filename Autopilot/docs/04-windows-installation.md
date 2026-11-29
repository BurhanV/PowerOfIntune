# 04 — Windows 11 ARM64 Installation

## 1. Boot the VM

In UTM, right-click the VM and select Run, or use its Play button. If prompted, press a key to boot from the installation ISO.

![Figure 4.1 — Start the VM](../screenshots/03-windows-installation/01-UTM-Run.png)

*Figure 4.1 — Start the VM.*


## 2. Complete Windows Setup

Select language and regional settings in the installer, then continue through Windows Setup.

![Figure 4.2 — Windows Setup language screen](../screenshots/03-windows-installation/02-SetupStarted.png)

*Figure 4.2 — Windows Setup language screen.*


Select Windows 11 Enterprise as used in the lab (or another appropriately licensed and supported edition).

![Figure 4.3 — Windows 11 Enterprise selection](../screenshots/03-windows-installation/03-SelectEdition.png)

*Figure 4.3 — Windows 11 Enterprise selection.*


## 3. Configure the installation disk

For a fresh, disposable VM, select its empty virtual disk. Windows Setup can create the required partitions. The lab screenshots show the Create Partition action and the resulting system, MSR (Microsoft Reserved) and primary partitions.

> The screenshots display a 40 GB disk and a Windows installation warning. The precise cause of the warning was not captured and the subsequent screenshot shows installation in progress. Use a correctly sized disk (at least 64 GB) and investigate any installation warning before proceeding. Do not delete partitions on a disk with data you need to retain.

![Figure 4.4 — Virtual disk before partition creation](../screenshots/03-windows-installation/04-EnablePartition.png)

*Figure 4.4 — Virtual disk before partition creation.*


![Figure 4.5 — Primary partition selected; warning still visible](../screenshots/03-windows-installation/05-InstallOnPrimary.png)

*Figure 4.5 — Primary partition selected; warning still visible.*


## 4. Wait for installation and stop at OOBE

Windows copies files and may restart several times. The notes estimate 20–30 minutes for installation; this is an estimate, not a measured benchmark.

![Figure 4.6 — Windows installation underway](../screenshots/03-windows-installation/06-StartedInstallation.png)

*Figure 4.6 — Windows installation underway.*


After installation, stop at the first country/region screen of Windows OOBE. This is where the next stage starts. Do not complete personal setup or create an ordinary desktop account before registering the VM for Autopilot.

The Windows Setup language screen earlier in the installation and the OOBE country/region screen after installation are different stages.

## Reference

- [UTM Windows 11 setup](https://docs.getutm.app/guides/windows/)
- [Microsoft manual Autopilot registration](https://learn.microsoft.com/en-us/autopilot/add-devices)

---

[Previous: Utm Vm Configuration](03-utm-vm-configuration.md) · [Project overview](../README.md) · [Next: Autopilot Registration](05-autopilot-registration.md)
