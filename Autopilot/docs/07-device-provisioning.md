# 07 — User-Driven Device Provisioning

## 1. Restart after profile assignment

After Intune shows the correct Autopilot profile as Assigned, restart the guest from the OOBE Command Prompt:

```cmd
shutdown /r
```

![Figure 7.1 — Restart the guest to re-enter OOBE](../screenshots/04-autopilot-registration/11-RestartToTriggerAutopilot.png)

*Figure 7.1 — Restart the guest to re-enter OOBE.*


The restart used in this lab allows OOBE to retry profile discovery. Keep network connectivity available. The reboot does not itself perform the Entra join or MDM enrollment.

## 2. Observe OOBE profile discovery

The device checks for updates during OOBE. This is followed by the organization-branded sign-in screen.

![Figure 7.2 — OOBE update check](../screenshots/04-autopilot-registration/12-CheckingForUpdates.png)

*Figure 7.2 — OOBE update check.*


![Figure 7.3 — Organization-branded sign-in screen](../screenshots/04-autopilot-registration/13-AuthenticationScreen.png)

*Figure 7.3 — Organization-branded sign-in screen.*


Windows contacts the Autopilot deployment service to identify its registered hardware and retrieve its deployment settings. The branded experience is consistent with that workflow. It is not evidence of a specific packet sequence or of completed Intune enrollment.

Sign in using the licensed lab enrollment user. Authentication, any applicable MFA and Conditional Access requirements, the Entra join, and automatic MDM enrollment are handled as part of the user-driven flow. Do not use the import administrator as the enrollment user merely because that account registered the device.

## 3. Monitor ESP

The configured ESP appears with three setup stages.

![Figure 7.4 — ESP showing device preparation in progress](../screenshots/04-autopilot-registration/14-ESP.png)

*Figure 7.4 — ESP showing device preparation in progress.*


| Stage | Typical responsibility |
|---|---|
| Device preparation | Prepare the device identity and management enrollment; initialize required management components. |
| Device setup | Track relevant device-targeted configuration and blocking applications. |
| Account setup | Track applicable user-targeted setup requirements. |

The exact items tracked vary with policy, app type and Windows version. A screenshot of the stages in progress is not proof that every app and policy finished.

## 4. Allow Windows updates and final setup to complete

The captured ESP configuration enables Windows updates, so updates and possible restarts can extend the provisioning time.

![Figure 7.5 — Windows update progress during setup](../screenshots/04-autopilot-registration/15-CompletingUpdates.png)

*Figure 7.5 — Windows update progress during setup.*


The implementation notes report successful completion and user access after this stage. No final desktop or completed ESP screenshot was provided; the subsequent Intune and Entra records are the strongest available evidence of successful enrollment and join.

The original notes estimate another 10–20 minutes for the final stage, but the total time depends on updates, network throughput, VM resources and the application workload. If the configured 60-minute ESP timeout is reached, capture diagnostics before retrying.

## References

- [Microsoft: User-driven Autopilot](https://learn.microsoft.com/en-us/autopilot/user-driven)
- [Microsoft: ESP configuration](https://learn.microsoft.com/en-us/intune/device-enrollment/windows/setup-status-page)

---

[Previous: Autopilot Configuration](06-autopilot-configuration.md) · [Project overview](../README.md) · [Next: Enrollment Validation](08-enrollment-validation.md)
