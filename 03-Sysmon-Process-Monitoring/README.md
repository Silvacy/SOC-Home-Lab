# Lab 03 - Sysmon and Process Monitoring

## Overview

This lab demonstrates Windows endpoint monitoring using Microsoft
Sysmon and Wazuh SIEM, focusing on process creation, account discovery
detection, process correlation, and executable hash verification.

## Environment

| Component | Technology |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Virtualization | VirtualBox |
| Endpoint Monitoring | Microsoft Sysmon |
| Scripting | PowerShell |
| Hash Algorithm | SHA-256 |

## Configuration

Sysmon was configured using XML schema 4.91 to monitor process
creation events (Event ID 1) and calculate SHA-256 hashes.

The Wazuh agent was configured to collect telemetry from the
Microsoft-Windows-Sysmon/Operational event channel.

Configuration files:

- [Sysmon Configuration](configuration/sysmon-config.xml)
- [Wazuh Configuration](configuration/wazuh-sysmon-config.xml)

## Process Creation Monitoring

The `whoami.exe` command was executed to validate Sysmon monitoring.

Sysmon successfully recorded the executable path, command line,
user identity, integrity level, process identifiers, parent process,
and SHA-256 hash.

![Process creation](screenshots/sysmon-process-creation.png)

## Account Discovery Detection

A controlled account discovery simulation was performed using:

```powershell
net user
```

Wazuh successfully detected the activity through Sysmon telemetry.

| Rule ID | Description | Level |
|---|---|---|
| 92031 | Discovery activity executed | 3 |
| 92033 | Discovery activity spawned via PowerShell execution | 3 |

![Account discovery alert](screenshots/account-discovery-alert.png)

## Process Tree Investigation

The ParentProcessGuid field was used to correlate process creation
events and reconstruct the execution chain.

```mermaid
flowchart TD
    A["powershell.exe - PID 18900"]
    B["net.exe - PID 9012"]
    C["net1.exe - PID 13592"]

    A --> B
    B --> C

    B --> D["Wazuh Rule 92033"]
    C --> E["Wazuh Rule 92031"]
```

![Parent process investigation](screenshots/parent-process-investigation.png)

### Event Timeline

November 30, 2026 (UTC-3)

| Time | Event |
|---|---|
| 19:09:19.980 | PowerShell launches net.exe |
| 19:09:20.016 | net.exe launches net1.exe |
| 19:09:22.712 | Wazuh records rule 92033 |
| 19:09:22.754 | Wazuh records rule 92031 |

## Alert Context Analysis

Two discovery alerts with identical rule IDs were compared to
distinguish suspected automated activity from manual execution.

| Indicator | Suspected Automated | Manual Simulation |
|---|---|---|
| User | SYSTEM | Local User |
| Integrity Level | System | High |
| Executable Directory | SysWOW64 | System32 |
| Working Directory | Wazuh Agent | SOC Lab |
| Assessment | Likely Benign | Authorized Test |

![Automated discovery alert](screenshots/automated-discovery-alert.png)

The working directory and execution privileges suggested that the
earlier activity may have originated from the Wazuh agent.

## SHA-256 Hash Verification

The executable hash recorded by Sysmon was compared against
the SHA-256 hash independently calculated using PowerShell.

```powershell
$actual = (Get-FileHash -Path $path -Algorithm SHA256).Hash
$actual -eq $expected
```

**Result:** True — both hashes matched.

![Hash verification](screenshots/hash-verification.png)

[PowerShell Verification Script](scripts/verify-hash.ps1)

## MITRE ATT&CK Mapping

| Technique | Name | Tactic |
|---|---|---|
| T1087 | Account Discovery | Discovery |
| T1087.001 | Local Account Discovery | Discovery |
| T1059.001 | PowerShell | Execution |

T1087 and T1059.001 were reported by Wazuh.
T1087.001 was identified through manual analysis.

## Incident Triage

| Category | Assessment |
|---|---|
| Classification | Benign True Positive |
| Activity | Authorized Security Simulation |
| Evidence of Compromise | None Identified in the Test |
| Containment Required | No |
| Escalation Required | No |
| Disposition | Closed |

## Skills Demonstrated

- Windows endpoint monitoring
- Sysmon and Wazuh integration
- Security alert triage
- Process tree reconstruction
- Process GUID correlation
- Event timeline analysis
- PowerShell scripting
- SHA-256 hash verification
- MITRE ATT&CK mapping

## Limitations

- No corresponding Wazuh alert for whoami.exe was identified.
- The suspected automated activity was not conclusively attributed.
- The investigation did not extend beyond the PowerShell process.
- Matching hashes alone do not establish executable legitimacy.

## Status

Completed - November 30, 2026
