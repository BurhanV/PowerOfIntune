# 08 — Enrollment Validation and Results

Registration, profile assignment, device join, management enrollment and compliance are different milestones. This stage validates the records that were captured after provisioning.

## 1. Verify the Intune managed device

Open Intune admin center → Devices → All devices → select the enrolled VM.

The original capture shows the generated `UTM-` device name (redacted in the published image), QEMU Virtual Machine model, corporate ownership, Intune management and a last check-in. The displayed compliance status is **In grace period**.

![Figure 8.1 — Intune managed device after provisioning](../screenshots/07-enrollment-validation/01-DeviceEnrolled.png)

*Figure 8.1 — Intune managed device after provisioning.*


This proves that a managed record exists and has checked in. In grace period should not be presented as a completed pass of all compliance requirements. Inspect the device's compliance policy and per-setting status to determine the relevant policy and deadline.

## 2. Verify the Microsoft Entra device

Open Microsoft Entra admin center → Devices → All devices → select the VM → Properties.

The captured record shows Enabled = Yes, Join type = Microsoft Entra joined, MDM = Microsoft Intune, Windows build `10.0.26100.4349`, and membership in `UTM-Autopilot`.

![Figure 8.2 — Enabled Microsoft Entra joined and Intune-managed device](../screenshots/07-enrollment-validation/02-EntraCheck.png)

*Figure 8.2 — Enabled Microsoft Entra joined and Intune-managed device.*


Entra also displays Compliant = Yes, whereas the separate Intune capture shows In grace period. These are different views and potentially different evaluation/reporting times. The reason for the discrepancy was not established; do not claim that all compliance requirements passed. Recheck both views and the underlying compliance reports after evaluation.

## 3. Client-Side Device Identity Validation

Following Windows Autopilot provisioning, client-side
validation is performed to verify the Microsoft Entra
device identity and registration status.

Open Command Prompt within the signed-in user's
Windows session and execute:

```cmd
dsregcmd /status
```

This command provides detailed information about
the device registration state, tenant association,
device authentication and user authentication status.

![Figure 8.3 — Client-side device registration status](../screenshots/07-enrollment-validation/03-DSRegCMD.png)

*Figure 8.3 — Microsoft Entra device identity validation using dsregcmd.*

### Understanding the Device State

| Parameter | Expected Value | Technical Significance |
|---|---|---|
| AzureAdJoined | YES | Device is joined to Microsoft Entra ID. |
| EnterpriseJoined | NO | Device is not joined to an on-premises Device Registration Service. |
| DomainJoined | NO | Device is not joined to on-premises Active Directory. |
| DeviceAuthStatus | SUCCESS | Device identity exists and is enabled in Microsoft Entra ID, provided the health check completes successfully. |
| DeviceId | Unique GUID | Identifier associated with the Microsoft Entra device object. |
| Thumbprint | Certificate thumbprint | Identifies the device authentication certificate. |
| TpmProtected | YES / NO | Indicates whether the device identity private key is protected by a TPM. |

For this cloud-native deployment, the expected join
state is:

```text
AzureAdJoined : YES
DomainJoined  : NO
```

This combination indicates a Microsoft Entra joined
device without a dependency on on-premises Active
Directory domain membership.

### Device Identity and Authentication

During Microsoft Entra join, a device identity is
established and associated with cryptographic keys
and a device authentication certificate.

This identity enables Windows to authenticate the
device against Microsoft Entra ID.

The DeviceId reported by dsregcmd can be compared
against the Device ID displayed in the Microsoft
Entra admin center to correlate the local device
with its corresponding cloud-side identity.

> [!NOTE]
> Microsoft Entra join and Microsoft Intune enrollment
> are separate processes. The presence of MDM URLs in
> dsregcmd output indicates tenant MDM configuration
> and does not independently prove successful
> Intune enrollment.

---

## 4. Primary Refresh Token (PRT) Validation

After validating the device identity, the next step
is to inspect the authentication state of the
signed-in Microsoft Entra user.

Within the output of:

```cmd
dsregcmd /status
```

Navigate to the **SSO State** section.

![Figure 8.4 — Primary Refresh Token validation](../screenshots/07-enrollment-validation/04-PRT.png)

*Figure 8.4 — Primary Refresh Token and Single Sign-On status.*

### Understanding the SSO State

| Parameter | Expected Value | Description |
|---|---|---|
| AzureAdPrt | YES | A Primary Refresh Token is available for the signed-in Microsoft Entra user. |
| AzureAdPrtUpdateTime | Timestamp | Time at which the PRT was last updated. |
| AzureAdPrtExpiryTime | Timestamp | Expiration time of the current PRT. |
| AzureAdPrtAuthority | Authentication authority | Authority associated with the PRT. |

### What is a Primary Refresh Token?

A Primary Refresh Token (PRT) is an authentication
artifact issued by Microsoft Entra ID that enables
Single Sign-On (SSO) across supported applications
and cloud resources.

On Microsoft Entra joined Windows devices, the
Cloud Authentication Provider (CloudAP) participates
in acquiring and maintaining the PRT during Windows
authentication.

The Web Account Manager (WAM) can subsequently
leverage the PRT to acquire application-specific
tokens.

### Simplified Authentication Workflow

```mermaid
flowchart TD
    A[User signs in to Windows] --> B[CloudAP authentication]
    B --> C[Microsoft Entra ID]
    C --> D[Primary Refresh Token issued]
    D --> E[PRT cached securely on Windows]
    E --> F[Web Account Manager]
    F --> G[Application-specific tokens]
    G --> H[Access to Microsoft 365 and cloud resources]
```

### Why is PRT Validation Important?

A valid PRT supports:

- Single Sign-On to Microsoft Entra integrated applications.
- Microsoft 365 application authentication.
- Device-aware authentication.
- Device identity information used in Conditional Access evaluations.
- Silent token acquisition where supported.

A missing or invalid PRT may result in repeated
authentication prompts or difficulties accessing
organizational resources.

> [!IMPORTANT]
> PRT validation must be performed in the context
> of the signed-in Microsoft Entra user.
>
> AzureAdPrt = YES does not independently establish
> Intune enrollment, device compliance or successful
> evaluation of every Conditional Access policy.

---

## 5. Device Identity and MDM Certificate Validation

Certificate inspection provides an additional
layer of client-side validation following Microsoft
Entra join and Microsoft Intune enrollment.

Open the Windows Run dialog:

```text
Win + R
```

Execute:

```cmd
certlm.msc
```

Navigate to:

```text
Certificates - Local Computer
    Personal
        Certificates
```

![Figure 8.5 — Device identity and MDM certificates](../screenshots/07-enrollment-validation/05-CERT.png)

*Figure 8.5 — Client-side certificate store inspection following device provisioning.*

### Understanding the Enrollment Certificates

The following certificates are relevant to this
deployment and should be identified by their issuer,
validity period and intended purpose.

| Certificate Issuer | Purpose |
|---|---|
| MS-Organization-Access | Microsoft Entra device identity and authentication. |
| Microsoft Intune MDM Device CA | Certificate-based authentication for Intune MDM communication. |

### Microsoft Entra Device Certificate

The MS-Organization-Access certificate is issued
during the Microsoft Entra device registration
process.

For Microsoft Entra joined Windows devices, this
certificate is stored in the Local Computer
Personal certificate store.

The certificate is associated with the device's
cryptographic identity and supports device
authentication against Microsoft Entra ID.

The certificate thumbprint can also be correlated
with the Thumbprint field displayed in:

```cmd
dsregcmd /status
```

### Microsoft Intune MDM Certificate

During Intune enrollment, an MDM certificate is
provisioned to the Windows device.

This certificate supports authenticated
communication between the Windows MDM client
and the Microsoft Intune management service.

This management channel facilitates operations
such as:

- Device management check-ins.
- Configuration Service Provider (CSP) policy delivery.
- Device inventory reporting.
- Compliance-related management operations.
- Supported remote device management actions.

The MDM enrollment certificate is separate from
the Microsoft Entra device identity certificate.

It is also separate from the authentication
mechanisms used by the Intune Management
Extension (IME).

### Certificate Validation Checklist

- Verify the certificate issuer.
- Verify the certificate validity period.
- Verify that the relevant certificate has an associated private key.
- Compare the Entra certificate thumbprint with dsregcmd output.
- Correlate certificate evidence with the Intune managed device record.
- Confirm that the device continues to check in successfully.

### Optional PowerShell Validation

The following read-only PowerShell command can
be used to inspect certificates in the Local
Computer Personal certificate store:

```powershell
Get-ChildItem Cert:\LocalMachine\My |
    Select-Object Subject, Issuer, Thumbprint,
        NotBefore, NotAfter, HasPrivateKey |
    Format-List
```

> [!WARNING]
> Do not delete enrollment certificates or export
> their private keys during routine validation.
> Certificate removal can disrupt device
> authentication or management communication.

---

## 6. Understanding the Three Validation Layers

Microsoft Entra device identity, user authentication
and Intune device management represent separate but
interconnected components of the modern Windows
endpoint architecture.

```mermaid
flowchart TD
    A[Windows 11 Endpoint] --> B[Device Identity]
    A --> C[User Authentication]
    A --> D[Device Management]

    B --> E[Microsoft Entra ID]
    C --> F[Primary Refresh Token]
    D --> G[Microsoft Intune]

    E --> H[MS-Organization-Access Certificate]
    F --> I[Single Sign-On]
    G --> J[MDM Enrollment Certificate]
```

| Validation Layer | Component | Evidence |
|---|---|---|
| Device Identity | Microsoft Entra ID | dsregcmd device state and Entra device record |
| User Authentication | Microsoft Entra PRT | SSO State |
| Device Authentication | Device Certificate | MS-Organization-Access |
| Device Management | Microsoft Intune | MDM certificate and managed device record |
| Device Compliance | Intune Compliance Engine | Compliance policy and per-setting evaluation |

No single validation artifact establishes the
health of every component.

Correlating cloud-side records with client-side
diagnostics provides a more reliable assessment
of the Windows Autopilot enrollment lifecycle.

---

## 7. Additional Validation Opportunities

Further client-side and workload validation can
be performed using:

| Component | Diagnostic Location |
|---|---|
| MDM scheduled tasks | Task Scheduler > Microsoft > Windows > EnterpriseMgmt |
| Enrollment registry | HKLM\SOFTWARE\Microsoft\Enrollments |
| Policy processing | HKLM\SOFTWARE\Microsoft\PolicyManager |
| MDM diagnostics | DeviceManagement-Enterprise-Diagnostics-Provider event logs |
| Device registration | User Device Registration event logs |
| Application deployment | Intune application installation reports |
| Compliance | Intune per-setting compliance reports |

A management synchronization can also be initiated
from:

```text
Settings
  > Accounts
    > Access work or school
      > Organization connection
        > Info
          > Sync
```

These checks provide additional evidence of
ongoing management health and policy enforcement.

Successful enrollment does not necessarily mean
that every assigned application, configuration
profile or compliance policy has completed
processing.

---

## Outcome

| Milestone | Evidence |
|---|---|
| Hardware identity registration | Successful Autopilot registration |
| Autopilot deployment profile | Assigned |
| Organization-specific OOBE | Organization-branded sign-in |
| Enrollment Status Page | Provisioning captured |
| Microsoft Entra device identity | Entra device record and dsregcmd capture |
| User authentication | PRT status captured |
| Client-side certificate validation | Local Computer certificate store captured |
| Intune enrollment | Managed device record and check-in |
| Final compliance evaluation | Requires further verification |
| Individual application and policy enforcement | Requires further verification |

This lab demonstrates Windows Autopilot deployment
on an Apple Silicon-hosted Windows 11 ARM64
virtual machine, with cloud-side enrollment evidence
and additional client-side identity, authentication
and certificate inspection.

---

## References

- [Microsoft — Windows Enrollment Guide](https://learn.microsoft.com/en-us/intune/device-enrollment/windows/guide)
- [Microsoft — Device Registration and Autopilot Troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/mem/intune/device-enrollment/azure-ad-device-registration-autopilot)
- [Microsoft — Troubleshoot Devices Using dsregcmd](https://learn.microsoft.com/en-us/entra/identity/devices/troubleshoot-device-dsregcmd)
- [Microsoft — Understanding Primary Refresh Tokens](https://learn.microsoft.com/en-us/entra/identity/devices/concept-primary-refresh-token)
- [Microsoft — Troubleshoot Primary Refresh Token Issues](https://learn.microsoft.com/en-us/entra/identity/devices/troubleshoot-primary-refresh-token)
- [Microsoft — Entra Device Management FAQ](https://learn.microsoft.com/en-us/azure/active-directory/devices/faq)
- [Microsoft — Intune Device Enrollment Guide](https://learn.microsoft.com/en-us/intune/intune-service/fundamentals/deployment-guide-enrollment)

---

[Previous: Device Provisioning](07-device-provisioning.md) · [Project overview](../README.md) · [Next: Troubleshooting](09-troubleshooting.md)
