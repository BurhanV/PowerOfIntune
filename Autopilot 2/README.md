# Windows Autopilot & Microsoft Intune

## Project Overview

This project documents a hands-on Windows provisioning and Microsoft Intune enrollment lab using Windows 11 ARM64 virtual machines hosted on Apple Silicon through UTM virtualization.

The documentation will cover configuration, deployment, device identity, enrollment validation, client-side diagnostics and troubleshooting.

## Lab Environment

| Component | Technology |
|---|---|
| Physical Host | Apple MacBook M1 |
| Hypervisor | UTM |
| Guest OS | Windows 11 ARM64 |
| Identity Provider | Microsoft Entra ID |
| Device Management | Microsoft Intune |
| Deployment Method | Windows Autopilot — planned |

## Documentation

- [Lab Architecture](docs/01-lab-architecture.md)
- [Tenant Preparation](docs/02-tenant-preparation.md)
- [UTM Virtual Machine Configuration](docs/03-utm-vm-configuration.md)
- [Windows Installation](docs/04-windows-installation.md)
- [Autopilot Device Registration](docs/05-autopilot-registration.md)
- [Autopilot Configuration](docs/06-autopilot-configuration.md)
- [Device Provisioning](docs/07-device-provisioning.md)
- [Enrollment Validation](docs/08-enrollment-validation.md)
- [Troubleshooting](docs/09-troubleshooting.md)

## Project Status

Under development.

## Disclaimer

This project is implemented in a dedicated lab environment for educational and technical demonstration purposes. Production configurations may require additional validation, security controls and infrastructure considerations.