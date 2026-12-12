# Incident Timeline — SOC-2026-001

## Overview

This timeline reconstructs the investigated activity using Windows Security logs, Sysmon, PowerShell Operational logs, Wazuh alerts, File Integrity Monitoring, and Microsoft Defender telemetry.

All timestamps are expressed in UTC on December 12, 2026, unless otherwise stated.

Original endpoint timestamps are preferred when available. Wazuh alert timestamps are used where original source timestamps were not retained.

## Monitoring Infrastructure Timeline

| Time | Event | Source |
|---|---|---|
| 10:31:25 | Agent buffer reached 90% capacity | Wazuh rule 202 |
| 10:31:26 | Agent buffer became full | Wazuh rule 203 |
| 10:31:40 | Agent buffer flooded | Wazuh rule 204 |
| 10:32:57 | Normal buffer load restored | Wazuh rule 205 |

These events preceded the main simulated authentication activity.

## Incident Timeline

| Time (UTC) | Activity | Evidence | Timestamp source |
|---|---|---|---|
| 10:38:26 | First failed authentication | Rule 100100 | Wazuh |
| 10:38:28 | Second failed authentication | Rule 100100 | Wazuh |
| 10:38:28.868 | Third failed authentication | Security 4625 | Windows |
| 10:38:30 | Authentication correlation alert | Rule 100101 | Wazuh |
| 10:38:32.705 | Successful interactive authentication | Security 4624 | Windows |
| 10:40:37 | Additional successful authentication | Rule 60118 | Wazuh |
| 10:41:00 | Additional failed authentication | Rule 100100 | Wazuh |
| 10:46:50.269 | Encoded PowerShell process creation | Sysmon 1 | Sysmon |
| 10:46:50 | Harmless decoded script block recorded | PowerShell 4104 | Windows |
| 10:47:58 | Incident file creation detected | Rule 554 | Wazuh |
| 10:49:07 | Incident file modified | Rule 550 | File modification time (FIM) |
| 10:49:09 | File modification alert generated | Rule 550 | Wazuh |
| 10:51:51.958 | DNS resolution of example.com | Sysmon 22 | Sysmon |
| 10:52:41.609 | Outbound TCP connection to 172.66.147.243:443 | Sysmon 3 | Sysmon |
| 10:54:34.001 | EICAR test file detected | Defender 1116 | Windows |
| 10:54:58.593 | EICAR remediation recorded | Defender 1117 | Windows |

## Correlation Findings

### Authentication to Process Execution

The successful authentication event and encoded PowerShell process shared Logon ID 0x836dea6.

### Parent-Child Process Relationship

PowerShell PID 300 launched encoded PowerShell PID 26892.

### File Modification

Who-data monitoring attributed the file modification to PowerShell PID 300.

### Network Activity

Sysmon DNS and network events were associated with the same Process GUID as the original PowerShell process.

### Malware Remediation

Microsoft Defender recorded detection and remediation approximately 24.59 seconds apart.

## Response Timeline

Following evidence collection, the temporary account was disabled, sessions were checked, the simulation artifacts were removed, and endpoint security checks were performed.

Exact response timestamps were not retained.

## Timeline Limitations

Wazuh alert timestamps represent alert processing chronology and may differ from original endpoint event timestamps.

Rounded timestamps should not be used to infer precise ordering between events occurring within the same second.

Some historical Windows events were processed after their original occurrence. These events were not treated as part of the simulated incident solely because their Wazuh alert timestamps overlapped the investigation period.

Missing SIEM alerts were supplemented using original endpoint logs.
