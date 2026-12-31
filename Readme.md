# PowerOfIntune

PowerShell tools and a Windows Autopilot lab for Microsoft Intune administrators. Choose a project below for its scripts, prerequisites, validation steps and operational risks.

## Find a project

| Task | Project | How it runs |
| --- | --- | --- |
| Collect an ODC archive for one support case | [Intune ODC log collector](Scripts/ODCLogCollection/README.md) | On demand · detection only |
| Investigate a nearly full C: drive | [Storage discovery](ScanDiskForLowStorage/README.md) | Detection only |
| Provision Windows 11 ARM64 on Apple Silicon | [Autopilot lab](Autopilot/README.md) | Guided lab |
| Install or replace shared printers | [Printer mapping](Printer%20Mapping/Readme.md) | Two separate user-context pairs |
| Check Office Click-to-Run policy and trigger updates | [Microsoft 365 Apps](M365OfficeForceUpdate/Readme.md) | SYSTEM pair · may close apps |
| Check installed codecs and request a Store scan | [Store codec updates](UpdateStoreApps/README.md) | SYSTEM pair |
| Find and uninstall runtimes below a chosen threshold | [.NET removal](Removal-DotNetVersions/Readme.md) | SYSTEM pair · destructive |
| Set a signing hash preference in classic Outlook | [Outlook S/MIME](OutlookSMIME_SHA256/Readme.md) | SYSTEM pair targeting the signed-in user |
| Apply a conditional Outlook cache policy | [Outlook cached mode](OutlookCacheMode/README.md) | Platform script and logon task |
| Disable matching touch devices | [Touchscreen control](DisableTouchScreen/README.md) | Platform script · changes input devices |

## Deploy a pilot

1. Download the files linked in the project guide or clone the repository.

   ```bash
   git clone https://github.com/BurhanV/PowerOfIntune.git
   cd PowerOfIntune
   ```

2. Review the code, paths, example versions and any policy settings. Record the original state and prepare a rollback before changing a device.
3. In the [Intune admin center](https://intune.microsoft.com/), go to **Devices → Manage devices → Scripts and remediations**. Use the project guide to choose a deployment type.
   - **Remediations** — Select **Create script package**. For a pair, upload the matching detection and remediation files. Detection exit code 1 triggers the second script. For detection only, leave the remediation field empty. Detection scripts can still perform work.
   - **Platform scripts** — Add the single Windows PowerShell script. Check the execution account before assigning it.
4. Use a 64-bit PowerShell host on 64-bit Windows. Choose **No** for logged-on credentials to run as SYSTEM or **Yes** for user context. Follow your signing policy.
5. Start with a test device. For on-demand packages, leave assignments empty and use **Devices → All devices → device → Run remediation**. Confirm the result on the endpoint before expanding scope.

[Microsoft Learn on Remediations](https://learn.microsoft.com/en-us/intune/device-management/tools/deploy-remediations) · [Windows platform scripts](https://learn.microsoft.com/en-us/intune/device-management/tools/run-powershell-scripts-windows)

## Feedback and contributions

Open an [issue](https://github.com/BurhanV/PowerOfIntune/issues) with the project name, Windows build, execution context, expected result and actual behavior. Remove identifiers, credentials and sensitive logs. Include test and rollback steps with proposed changes.

## Disclaimer

These examples are provided "as is" without warranties. Use them at your own discretion and risk. To the fullest extent permitted by applicable law, the author is not liable for loss or damage arising from their use.

Maintained by [Burhan Vejalpurwala](https://github.com/BurhanV).
