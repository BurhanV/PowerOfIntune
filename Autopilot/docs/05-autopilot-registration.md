# 05 — Windows Autopilot Registration

This stage registers the VM's hardware identity with classic Windows Autopilot, before user-driven provisioning. For a lab, manual registration is appropriate; for enterprise purchases, OEM or reseller registration is generally preferred where available.

## 1. Open PowerShell during OOBE

At the Windows country/region screen after installation, press `Shift + F10`. On a Mac keyboard, `Fn + Shift + F10` may be required depending on keyboard settings. If available, an administrator Command Prompt opens.

Type:

```cmd
powershell
```

![Figure 5.1 — Windows OOBE country/region screen](../screenshots/04-autopilot-registration/01-LanguageScreen.png)

*Figure 5.1 — Windows OOBE country/region screen.*


![Figure 5.2 — PowerShell session opened during OOBE](../screenshots/04-autopilot-registration/02-OpenCommandPrompt.png)

*Figure 5.2 — PowerShell session opened during OOBE.*


## 2. Collect and upload the hardware hash

The lab used `Get-WindowsAutopilotInfoCommunity`, a community-maintained PowerShell Gallery package, rather than the Microsoft-documented `Get-WindowsAutopilotInfo` script.

Review the script source and permissions before executing it, verify that the package is approved for use, and use a dedicated authorized administrator. Installing a script from a public repository and granting Graph permissions is a privileged operation.

The original screenshot shows `Set-ExecutionPolicy Bypass` without a scope. For repeat runs, use a process-scoped setting so that it does not persist beyond the current PowerShell session:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
Install-Script -Name Get-WindowsAutopilotInfoCommunity
Get-WindowsAutopilotInfoCommunity.ps1 -Online
```

The online method collects the hardware hash and uploads the device registration to the selected tenant. Follow the authentication prompts and verify the tenant before approving any required consent. The import administrator and the eventual enrollment user are different roles.

![Figure 5.3 — Community script installation and online registration invocation](../screenshots/04-autopilot-registration/03-FetchHardwareHash.png)

*Figure 5.3 — Community script installation and online registration invocation.*


The following capture shows one device imported successfully, with an elapsed import time of 64 seconds and subsequent sync reported by the script. This is an observation from this run, not a service-level guarantee.

![Figure 5.4 — Successful import and sync; identifiers redacted](../screenshots/04-autopilot-registration/04-SuccessfulImported.png)

*Figure 5.4 — Successful import and sync; identifiers redacted.*


The Microsoft-documented alternative, not used in this lab, is:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
Install-Script -Name Get-WindowsAutopilotInfo
Get-WindowsAutopilotInfo -Online
```

Do not run both imports on the same device. A CSV-based import is another option documented by Microsoft.

## 3. Validate the registration in Intune

Open Intune admin center → Devices → Windows → Windows enrollment → Windows Autopilot devices (Devices).

Locate the VM by its synthetic serial. Manufacturer and model are reported as QEMU and QEMU Virtual Machine. At this point the profile status was **Not assigned**.

![Figure 5.5 — Autopilot registration visible before profile assignment](../screenshots/04-autopilot-registration/05-DeviceVisibleOnIntune.png)

*Figure 5.5 — Autopilot registration visible before profile assignment.*


The device also appeared in Entra ID as a pre-created, disabled device object, with unknown OS and no MDM value. This is the identity placeholder used by Autopilot; it is not an enrolled device yet. A restart alone does not enable this object: the successful device join during provisioning is the important transition.

![Figure 5.6 — Pre-created Entra device object before join](../screenshots/04-autopilot-registration/06-EntraSyntethicRecord.png)

*Figure 5.6 — Pre-created Entra device object before join.*


## 4. Install UTM guest tools while waiting

In this run, guest tools were installed while the deployment profile was being assigned. From the OOBE command prompt, run:

```cmd
explorer
```

Open the mounted UTM Guest Tools drive and launch the installer. The captured package version was `0.1.271`; versions and behavior may change. Install before registration instead if network drivers are required to make the online import possible.

![Figure 5.7 — Guest tools installer on mounted media](../screenshots/04-autopilot-registration/07-InstallGuestTool.png)

*Figure 5.7 — Guest tools installer on mounted media.*


![Figure 5.8 — UTM guest tools installation in progress](../screenshots/04-autopilot-registration/08-Installation.png)

*Figure 5.8 — UTM guest tools installation in progress.*


## 5. Wait for the deployment profile

Refresh the Autopilot devices list. If needed, request Sync in the portal and allow time for dynamic membership and profile assignment. The screenshots record the progression from Pending to Assigned.

![Figure 5.9 — Profile assignment pending](../screenshots/04-autopilot-registration/09-ProfileAssignmentStarted.png)

*Figure 5.9 — Profile assignment pending.*


![Figure 5.10 — Profile assigned; enrollment state still Not enrolled](../screenshots/04-autopilot-registration/10-AutopilotProfileAssigned.png)

*Figure 5.10 — Profile assigned; enrollment state still Not enrolled.*


Verify that the intended profile (`BVW UTM Autopilot Standard`) is assigned before continuing. User assignment was not configured in the captured profile record; that step is optional for this scenario.

Proceed to the [profile configuration reference](06-autopilot-configuration.md) and [device provisioning](07-device-provisioning.md).

## References

- [Microsoft: Manual registration](https://learn.microsoft.com/en-us/autopilot/add-devices)
- [Microsoft: Autopilot registration overview](https://learn.microsoft.com/en-us/autopilot/registration-overview)
- [PowerShell Gallery: Autopilot script packages](https://www.powershellgallery.com/packages?q=get-windowsautopilotinfo)
- [UTM: Windows guest support](https://docs.getutm.app/guest-support/windows/)

---

[Previous: Windows Installation](04-windows-installation.md) · [Project overview](../README.md) · [Next: Autopilot Configuration](06-autopilot-configuration.md)
