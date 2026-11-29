# Autopilot enrollment flow

```mermaid
flowchart LR
    subgraph HOST["Apple MacBook M1 / macOS"]
        UTM["UTM / QEMU"] --> VM["Windows 11 Enterprise ARM64 VM"]
    end
    subgraph CLOUD["Microsoft cloud services"]
        AP["Windows Autopilot deployment service"]
        ID["Microsoft Entra ID"]
        MDM["Microsoft Intune"]
    end
    ADMIN["Lab administrator"] --> MDM
    MDM -->|"Registration and profile configuration"| AP
    ID -->|"Device group membership"| MDM
    VM -->|"Hardware identity / profile discovery"| AP
    AP -->|"OOBE configuration"| VM
    VM <-->|"Authentication and device join"| ID
    VM <-->|"MDM enrollment and policy / app management"| MDM
```

[Return to lab architecture](../docs/01-lab-architecture.md)
