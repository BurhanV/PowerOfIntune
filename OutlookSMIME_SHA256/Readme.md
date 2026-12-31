# Classic Outlook S/MIME signing preference

[Detection](Detection_OutlookSMIME.ps1) checks two policy values for the signed-in user. [Remediation](Remediation_OutlookSMIME.ps1) writes the SHA-256 signing preference for classic Outlook. Certificate enrollment, trust and message encryption are outside this package.

## Registry values

Under `HKEY_USERS\<SID>\Software\Policies\Microsoft\office\16.0\outlook\security` the scripts expect the following settings.

| Name | Type | Expected value |
| --- | --- | --- |
| UseAlternateDefaultHashAlg | DWORD | 1 |
| DefaultHashOID | String | 2.16.840.1.101.3.4.2.1 |

## Pilot and verify

1. Record the original policy values and check for conflicting Group Policy or Intune settings. Use a device with a signed-in test user and a working signing certificate.
2. Configure the linked files as a [Remediations pair](../Readme.md#deploy-a-pilot) running as SYSTEM. The scripts resolve the user through `Win32_ComputerSystem.UserName` and translate the account to a SID. No detected session can return exit 1. Check the logs before interpreting that as policy drift.
3. Inspect `registry_detect.log` and `registry_patch.log` in `%ProgramData%\RegistryScript`. Verify the registry values in the intended user's hive.
4. Restart Outlook and inspect a signed test message to confirm the effective digest algorithm. For rollback, stop the assignment and restore the prior values, removing only those originally absent.

The filenames now use `SMIME` to support Windows checkouts. Update any tooling that referenced the older filenames.
