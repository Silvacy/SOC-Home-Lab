# Lab 04 — Suspicious PowerShell Activity

## Overview

This lab focuses on detecting and investigating potentially suspicious PowerShell activity using Wazuh, Sysmon, PowerShell Script Block Logging, Module Logging and File Integrity Monitoring (FIM).

Controlled simulations were performed to investigate environment discovery, Base64 decoding, encoded command execution and file download activity.

The lab also demonstrates cross-source event correlation, alert triage and troubleshooting of SIEM visibility limitations.

## Objectives

- Configure PowerShell Script Block Logging and Module Logging.
- Forward PowerShell Operational events to Wazuh.
- Detect potentially suspicious PowerShell activity.
- Investigate process ancestry and execution context.
- Correlate Sysmon, PowerShell and FIM telemetry.
- Verify downloaded file integrity using SHA256.
- Map observed behavior to MITRE ATT&CK.
- Investigate differences between event collection and alert generation.

## Environment

| Component | Technology |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Virtualization | VirtualBox |
| Endpoint monitoring | Sysmon |
| Scripting environment | Windows PowerShell 5.1 |
| File monitoring | Wazuh FIM with Who-data |
| Monitored directory | C:\SOC-Lab |

## Configuration

PowerShell Script Block Logging and Module Logging were enabled through Windows registry policies.

The Wazuh agent was configured to collect events from the Microsoft-Windows-PowerShell/Operational channel.

| Event ID | Description |
|---|---|
| 4103 | PowerShell Module Logging |
| 4104 | PowerShell Script Block Logging |
| Sysmon 1 | Process creation |

Configuration files are available in the `configuration/` directory.

## 1. Environment Discovery

PowerShell environment discovery was simulated using:

```powershell
Get-ChildItem Env:
```

Wazuh generated Rule 91819, Level 4.

The rule classified the activity as filesystem discovery (T1083), although the command enumerates the PowerShell environment provider rather than filesystem directories.

This highlights the importance of validating detection descriptions and MITRE mappings against actual command behavior.

![Environment discovery](screenshots/manual-environment-discovery.png)

## 2. Automated PowerShell Activity Investigation

Wazuh generated Rule 91816, Level 4, for PowerShell activity involving environment variables.

The captured script exported local security policy settings, searched for the account lockout reset configuration and removed the temporary file.

Sysmon process creation telemetry identified the Wazuh agent as the parent process, running under the SYSTEM account.

| Field | Finding |
|---|---|
| PowerShell process ID | 22656 |
| Parent process ID | 3756 |
| Parent executable | wazuh-agent.exe |
| Execution account | SYSTEM |
| PowerShell rule | 91816 |
| Sysmon rule | 92021 |

The activity was provisionally classified as benign automated security assessment behavior. The exact Wazuh assessment check was not independently verified.

![Process correlation](screenshots/powershell-process-correlation.png)

## 3. Module Logging and SIEM Troubleshooting

PowerShell Module Logging was validated using the Get-Process cmdlet.

Event ID 4103 recorded command invocation and parameter information.

Although no corresponding alert was initially visible in Wazuh Threat Hunting, temporary JSON archiving on the Wazuh manager confirmed that the events were being received.

Linux utilities including grep and jq were used to inspect archived events.

The original archive configuration was restored after troubleshooting.

This investigation demonstrated that successful event collection does not necessarily result in alert generation.

![Module logging archive validation](screenshots/module-logging-archive-details.png)

## 4. Encoded PowerShell Command Execution

A harmless PowerShell command was converted to Base64 using UTF-16LE encoding.

```powershell
$command = "Write-Output 'SOC-LAB04-ENCODED-TEST'"
$encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
```

The encoded content was decoded without execution:

```powershell
[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($encoded))
```

The controlled command was subsequently executed:

```powershell
powershell.exe -NoProfile -EncodedCommand $encoded
```

### Detection Results

| Rule ID | Level | Description |
|---|---|---|
| 91809 | 10 | PowerShell script may be using Base64 decoding method |
| 92057 | 12 | PowerShell spawned another PowerShell process with an encoded command |

![Encoded PowerShell alerts](screenshots/encoded-powershell-alerts.png)

### Process Investigation

Sysmon captured the encoded command line and the parent-child process relationship.

| Field | Value |
|---|---|
| Parent process | powershell.exe |
| Parent PID | 15728 |
| Child process | powershell.exe |
| Child PID | 9476 |
| Integrity level | High |
| Event ID | 1 |

Windows PowerShell Event ID 4104 independently captured the decoded script contents.

The matching child process ID and timestamps confirmed cross-source correlation.

![Encoded process details](screenshots/encoded-powershell-process-details.png)

![Decoded script correlation](screenshots/encoded-command-pid-correlation.png)

### Event Timeline (UTC)

| Timestamp | Activity |
|---|---|
| 13:46:19.337 | Base64 decoding in parent PowerShell |
| 13:47:24.578 | Encoded child process creation |
| 13:47:24.789 | Decoded script block recorded |

The detections were classified as benign true positives because the monitored behavior occurred during an authorized simulation.

## 5. PowerShell Download Activity

A harmless HTML resource was downloaded into the monitored directory.

```powershell
Invoke-WebRequest -Uri "https://example.com/" -OutFile "C:\SOC-Lab\download-test2.txt" -UseBasicParsing
```

The activity simulated file transfer behavior associated with MITRE ATT&CK T1105.

### File Integrity Monitoring

Wazuh generated Rule 554, Level 5, for file creation.

| Field | Result |
|---|---|
| File | download-test2.txt |
| File size | 577 bytes |
| Responsible process | powershell.exe |
| Process ID | 19068 |
| Monitoring mode | Who-data |
| Event | Added |

![Download FIM alert](screenshots/powershell-download-fim-alert.png)

PowerShell Event ID 4104 recorded the download command, source URL and destination path.

The matching process ID confirmed the relationship between the PowerShell command and the file creation event.

![Download process correlation](screenshots/powershell-download-pid-correlation.png)

### Hash Verification

The downloaded file was independently hashed using SHA256.

```powershell
Get-FileHash -Path "C:\SOC-Lab\download-test2.txt" -Algorithm SHA256
```

The calculated hash matched the value recorded by Wazuh:

```text
25ddf2c883e0d1958ea971d279a7e4f0fd446724ee3db7db19dadabd4a62e484
```

![Hash verification](screenshots/download-hash-verification.png)

## MITRE ATT&CK Mapping

| Technique ID | Technique | Evidence |
|---|---|---|
| T1059.001 | PowerShell | Rule 92057 |
| T1140 | Deobfuscate/Decode Files or Information | Rule 91809 |
| T1082 | System Information Discovery | Rule 91816 |
| T1083 | File and Directory Discovery | Rule 91819 — mapping mismatch observed |
| T1070.004 | File Deletion | Rule 92021 — deletion command observed |
| T1105 | Ingress Tool Transfer | Controlled download simulation |

These mappings describe observed or simulated behavior and do not establish malicious intent.

## Detection Limitations

- The specific decoded child-process script block was verified locally but its reception by Wazuh was not independently confirmed.
- No download-specific Wazuh alert was observed during the file transfer simulation.
- Reception of the specific download script block by Wazuh remains unverified.
- Network connection monitoring was not tested in this lab.
- The cause of timestamp discrepancies between some Windows events and Wazuh alerts was not established.
- Module Logging was validated for the Microsoft.PowerShell.Management module; coverage of every module was not independently tested.

## Skills Demonstrated

- PowerShell security monitoring
- Windows Event Log analysis
- SIEM configuration and troubleshooting
- Sysmon process investigation
- Base64 decoding and analysis
- File Integrity Monitoring
- Cryptographic hash verification
- Cross-source event correlation
- MITRE ATT&CK mapping
- Alert triage and classification

## Conclusion

This lab demonstrated how multiple endpoint telemetry sources can be combined to investigate suspicious PowerShell behavior.

The simulations highlighted the importance of analyzing actual command contents, process ancestry and execution context instead of relying exclusively on alert severity or detection descriptions.

All activities were performed in an authorized home lab using harmless commands and files.
