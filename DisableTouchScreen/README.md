# Disable matching touch devices

[Disable-TouchScreen.ps1](Disable-TouchScreen.ps1) changes Plug and Play device state immediately. It checks HID hardware IDs for the touchscreen usage or matches friendly names containing `Touch` or `Tactile`. It skips instance IDs starting with `USB`. These checks can also match other devices, including touchpads.

## Test and recover

1. Connect a working keyboard and mouse and confirm an alternate management path. Record enabled devices and instance IDs before running the script.

   ```powershell
   Get-PnpDevice -Class HIDClass -PresentOnly | Select-Object Status, FriendlyName, InstanceId
   ```

2. Review matches on each hardware model. Deploy as a [Windows platform script](../Readme.md#deploy-a-pilot) running as SYSTEM to one pilot device.
3. Review `C:\ProgramData\Disable-InternalTouch.log`. Repeat the inventory and test input directly. The script suppresses some errors and can exit 0 even when a disable operation failed.
4. To roll back, remove the assignment and run the following in elevated PowerShell for each device you confirmed was enabled before the change.

   ```powershell
   Enable-PnpDevice -InstanceId '<recorded instance ID>' -Confirm
   ```
