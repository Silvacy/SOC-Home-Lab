# SOC Home Lab

## Overview

This repository documents my hands-on cybersecurity home lab, focused on Security Operations Center (SOC) operations, endpoint monitoring, threat detection, alert triage and incident investigation.

The environment uses Wazuh SIEM to collect, analyze and correlate security events from a Windows endpoint.

Each lab includes controlled simulations, configuration files, reproducible scripts, detection evidence, investigation results and observed limitations.

## Lab Environment

| Component | Technology |
|---|---|
| Host OS | Windows 11 |
| Virtualization | Oracle VirtualBox |
| SIEM | Wazuh |
| SIEM Server | Linux VM |
| Endpoint Monitoring | Wazuh Agent and Sysmon |
| File Monitoring | Wazuh FIM and Who-data |
| Scripting | PowerShell |
| PowerShell Monitoring | Script Block Logging and Module Logging |
| Log Analysis | Windows Event Viewer, grep and jq |
| Security Framework | MITRE ATT&CK |

## Architecture

```mermaid
flowchart TD
    A[Windows 11 Endpoint] --> B[Windows Event Logs]
    A --> C[Sysmon]
    A --> H[PowerShell Logging]
    A --> I[File Integrity Monitoring]
    C --> B
    H --> B
    B --> D[Wazuh Agent]
    I --> D
    D --> E[Wazuh Manager - Linux VM]
    E --> J[Wazuh Indexer]
    J --> F[Wazuh Dashboard]
    F --> G[Security Investigation]
```

## Completed Labs

| Lab | Description | Status |
|---|---|---|
| [01 - Authentication Monitoring](./01-Authentication-Monitoring/) | Windows authentication failure investigation | Completed |
| [02 - File Integrity Monitoring](./02-File-Integrity-Monitoring/) | File integrity, hash analysis and user attribution | Completed |
| [03 - Sysmon and Process Monitoring](./03-Sysmon-Process-Monitoring/) | Process correlation and account discovery detection | Completed |
| [04 - Suspicious PowerShell Activity](./04-Suspicious-PowerShell-Activity/) | PowerShell logging, encoded command detection, file download investigation and SIEM troubleshooting | Completed |

## Detection Coverage

| Activity | Telemetry Source | Status |
|---|---|---|
| Failed authentication | Windows Security Event 4625 | Validated |
| File creation, modification and deletion | Wazuh FIM | Validated |
| User and process attribution | Wazuh Who-data | Validated |
| Process creation | Sysmon Event 1 | Validated |
| Account discovery | Sysmon and Wazuh | Validated |
| PowerShell script execution | PowerShell Event 4104 | Validated |
| PowerShell module activity | PowerShell Event 4103 | Collection validated |
| Environment discovery | PowerShell and Wazuh | Validated |
| Base64 decoding | Wazuh Rule 91809 | Validated |
| Encoded PowerShell execution | Wazuh Rule 92057 | Validated |
| PowerShell file transfer | PowerShell and FIM | Partially validated |
| Network connections | Sysmon Event 3 | Planned |
| Brute-force attacks | Windows Security Events | Planned |

PowerShell file transfer was confirmed through local Script Block Logging and Wazuh FIM. A dedicated download-specific Wazuh alert was not observed.

## MITRE ATT&CK Coverage

| Technique ID | Technique |
|---|---|
| T1087 | Account Discovery |
| T1059.001 | PowerShell |
| T1082 | System Information Discovery |
| T1083 | File and Directory Discovery |
| T1070.004 | File Deletion |
| T1140 | Deobfuscate/Decode Files or Information |
| T1105 | Ingress Tool Transfer |

These techniques represent observed detection mappings or controlled simulations. Individual lab documentation describes the supporting evidence, mapping limitations and investigation results.

## Skills Demonstrated

### Security Monitoring

- SIEM deployment and configuration
- Windows security event analysis
- Endpoint security monitoring
- File Integrity Monitoring (FIM)
- Microsoft Sysmon
- PowerShell Script Block Logging
- PowerShell Module Logging

### Threat Detection and Investigation

- Security alert triage and classification
- Process tree reconstruction
- Process ID and GUID correlation
- Cross-source event correlation
- Event timeline reconstruction
- Base64 encoding and decoding analysis
- Cryptographic hash verification
- MITRE ATT&CK analysis
- Identification of potential detection gaps

### System Administration and Troubleshooting

- Windows registry and security policy configuration
- Wazuh agent and manager configuration
- Raw event analysis using Wazuh JSON archives
- Linux log analysis using grep and jq
- PowerShell security automation
- Event collection and alert generation troubleshooting
- Technical
