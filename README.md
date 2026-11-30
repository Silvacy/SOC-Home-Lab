# SOC Home Lab

## Overview

This repository documents my hands-on cybersecurity home lab,
focused on Security Operations Center (SOC) operations, endpoint
monitoring, threat detection, alert triage, and incident investigation.

The environment uses Wazuh SIEM to collect, analyze, and correlate
security events from a Windows endpoint.

## Lab Environment

| Component | Technology |
|---|---|
| Host OS | Windows 11 |
| Virtualization | Oracle VirtualBox |
| SIEM | Wazuh |
| SIEM Server | Linux VM |
| Endpoint Monitoring | Wazuh Agent and Sysmon |
| Scripting | PowerShell |
| Security Framework | MITRE ATT&CK |

## Architecture

```mermaid
flowchart TD
    A[Windows 11 Endpoint] --> B[Windows Event Logs]
    A --> C[Sysmon]
    C --> B
    B --> D[Wazuh Agent]
    A --> D
    D --> E[Wazuh Manager - Linux VM]
    E --> F[Wazuh Dashboard]
    F --> G[Security Investigation]
```

## Completed Labs

| Lab | Description | Status |
|---|---|---|
| [01 - Authentication Monitoring](./01-Authentication-Monitoring/) | Windows authentication failure investigation | Completed |
| [02 - File Integrity Monitoring](./02-File-Integrity-Monitoring/) | File integrity, hash analysis and user attribution | Completed |
| [03 - Sysmon and Process Monitoring](./03-Sysmon-Process-Monitoring/) | Process correlation and account discovery detection | Completed |

## Skills Demonstrated

- SIEM deployment and configuration
- Windows security event analysis
- Endpoint security monitoring
- File Integrity Monitoring (FIM)
- Microsoft Sysmon
- Process tree reconstruction
- Process GUID correlation
- Event timeline analysis
- Cryptographic hash verification
- PowerShell security automation
- Security alert triage
- MITRE ATT&CK analysis
- Security investigation documentation

## Planned Labs

- Suspicious PowerShell activity
- Network connection monitoring
- Threat intelligence and malware detection
- Brute-force detection
- Custom Wazuh detection rules
- MITRE ATT&CK investigation
- Incident response simulation

## Certifications

- CompTIA Security+
- ISC2 Certified in Cybersecurity (CC)

## Disclaimer

All activities documented in this repository were conducted
in a controlled, authorized home lab environment for
educational purposes.

This repository is continuously updated as I develop
my practical cybersecurity skills.
