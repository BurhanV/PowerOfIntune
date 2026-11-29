# 02 — Tenant Preparation

The tenant, identities and licenses already existed before this lab. The following screenshots document the prerequisites and settings that were verified; this is not a record of building a new tenant from scratch.

## 1. Verify the enrollment user's identity and license

Open [Microsoft 365 admin center](https://admin.microsoft.com/) → Users → Active users → select the lab user → Licenses and apps.

The user needs the appropriate Intune and Microsoft Entra licensing for this user-driven automatic MDM enrollment scenario. The screenshot shows Microsoft 365 E5 (no Teams) inherited through a group; it is not evidence of a new direct license assignment. Verify the required service plans are enabled and the user's account is permitted to sign in.

![Figure 2.1 — Group-inherited Microsoft 365 E5 license](../screenshots/01-tenant-preparation/01-AssigningLicense.png)

*Figure 2.1 — Group-inherited Microsoft 365 E5 license.*


## 2. Enable automatic MDM enrollment

In [Intune admin center](https://intune.microsoft.com/), navigate to Devices → Enrollment (Windows) → Automatic Enrollment, or open the Microsoft Intune Mobility (MDM and WIP) settings in Entra.

| MDM user scope | Meaning |
|---|---|
| None | Users are not in scope for automatic MDM enrollment. |
| Some | Only users in selected groups are in scope. |
| All | All eligible users are in scope. |

This lab uses **All**. In a production pilot, use a scoped group where appropriate and assess the effect of changing an existing setting. The separate switch for disabling MDM enrollment when adding a work or school account is enabled in the screenshot; this is not a switch that disables the Entra join-based Autopilot enrollment flow.

![Figure 2.2 — MDM user scope set to All](../screenshots/01-tenant-preparation/02-MDMScope.png)

*Figure 2.2 — MDM user scope set to All.*


## 3. Configure the Autopilot device group

Open [Microsoft Entra admin center](https://entra.microsoft.com/) → Groups → All groups. The screenshot shows the `UTM-Autopilot` security group with dynamic device membership. The following documented rule targets devices registered with classic Autopilot:

```text
(device.devicePhysicalIDs -any (_ -startsWith "[ZTDid]"))
```

The marker is an Autopilot-related device attribute, not the raw hardware hash. Despite its name, this rule is not restricted to UTM: it can match all classic Autopilot registered devices in the tenant. For a more isolated design, tag lab devices during registration and use a rule such as:

```text
(device.devicePhysicalIds -any (_ -eq "[OrderID]:UTM-LAB"))
```

The group-tag-specific rule is an alternative, not the rule used in this run. Dynamic group processing and profile assignment are asynchronous.

![Figure 2.3 — Dynamic Autopilot device membership rule](../screenshots/01-tenant-preparation/03-DynamicZTDIDGroup.png)

*Figure 2.3 — Dynamic Autopilot device membership rule.*


## 4. Review Windows enrollment platform restrictions

In Intune, navigate to Devices → Windows → Windows enrollment → Enrollment restrictions. The default All Users platform restriction shown allows Windows MDM enrollment and personally owned Windows devices. Autopilot-registered devices are generally treated as corporate-owned.

This is a lab setting, not a recommendation to allow personal enrollment across an enterprise. Apply restrictions according to the organization’s ownership and security requirements.

![Figure 2.4 — Default platform enrollment restriction](../screenshots/01-tenant-preparation/04-PlatformRestriction.png)

*Figure 2.4 — Default platform enrollment restriction.*


## 5. Review device limit restrictions

The default Intune device limit shown is 15. **Intune's per-user device limit restriction does not apply to Windows Autopilot enrollment.** Microsoft Entra's maximum devices per user setting is a separate control and should be checked for user-driven Entra join. The lab did not capture the Entra limit or device join permission settings.

![Figure 2.5 — Default Intune device limit of 15](../screenshots/01-tenant-preparation/05-DeviceLimitRestriction.png)

*Figure 2.5 — Default Intune device limit of 15.*


## 6. Prepare the deployment profile and ESP

Before the VM reaches OOBE, ensure that the classic Autopilot user-driven Microsoft Entra join profile and the Enrollment Status Page (ESP) are already configured and assigned to the device group.

The lab uses the `BVW UTM Autopilot Standard` deployment profile and `UTM-ESP`. Their settings and screenshots are documented in [stage 06](06-autopilot-configuration.md). Configure and assign the required Company Portal app separately; selecting a blocking app in ESP does not itself assign the app.

## Readiness checklist

- [x] Lab user and E5 license visible.
- [x] MDM user scope set to All.
- [x] Dynamic Autopilot group configured.
- [x] Default platform and Intune device limit reviewed.
- [x] Deployment profile and ESP assignment visible.
- [ ] For a repeatable deployment, independently confirm Entra join permissions, Entra device limit, enabled service plans and required app assignment; these were not captured separately.

## References

- [Automatic MDM enrollment](https://learn.microsoft.com/en-us/intune/intune-service/enrollment/windows-enroll)
- [Autopilot groups](https://learn.microsoft.com/en-us/autopilot/enrollment-autopilot)
- [Enrollment restrictions](https://learn.microsoft.com/en-us/intune/device-enrollment/restrictions)
- [Intune and Entra device limits](https://learn.microsoft.com/en-us/intune/device-enrollment/limits-intune-entra)

---

[Previous: Lab Architecture](01-lab-architecture.md) · [Project overview](../README.md) · [Next: Utm Vm Configuration](03-utm-vm-configuration.md)
