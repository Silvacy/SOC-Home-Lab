# SOC Home Lab

## Overview

This project documents the development of a Security Operations Center (SOC) home lab focused on security monitoring, threat detection, log analysis, and incident investigation.

The environment simulates real-world SOC activities using a Windows endpoint monitored by Wazuh SIEM, Sysmon, Microsoft Defender Antivirus, and native Windows security logging.

The primary objective is to develop practical cybersecurity skills through controlled security simulations, telemetry analysis, event correlation, threat intelligence enrichment, and security incident investigation.

**Current progress: 7/10 labs completed (70%)**

## Lab Architecture

| Component | Technology |
|---|---|
| Monitored endpoint | Windows 11 |
| Virtualization | Oracle VirtualBox |
| SIEM | Wazuh |
| Endpoint monitoring | Wazuh Agent |
| System monitoring | Microsoft Sysmon |
| Antivirus | Microsoft Defender Antivirus |
| Malware simulation | EICAR |
| Event analysis | Windows Event Viewer |
| Command-line analysis | PowerShell, Linux, jq |
| Threat intelligence | VirusTotal, IPinfo |
| Threat framework | MITRE ATT&CK |

### Monitoring Architecture

```mermaid
flowchart TD
    subgraph ENDPOINT["Windows 11 Endpoint"]
        A("Windows Security Logs")
        B("Sysmon Telemetry")
        C("PowerShell Logs")
        D("File Integrity Monitoring")
        K("Microsoft Defender")
        E("Wazuh Agent")

        A & B & C & D & K --> E
    end

    subgraph SIEM["Wazuh SIEM · Linux VM"]
        F("Wazuh Manager")
        G("Wazuh Indexer")
        H("Wazuh Dashboard")

        F --> G --> H
    end

    E -->|Event Forwarding| F
    H --> I("SOC Analyst")
    I --> J("Alert Triage & Investigation")
    L("VirusTotal & IPinfo") -->|Threat Intelligence| J
    J --> M("Incident Classification")

    classDef endpoint fill:#172554,stroke:#60a5fa,color:#ffffff
    classDef agent fill:#164e63,stroke:#22d3ee,color:#ffffff
    classDef siem fill:#312e81,stroke:#818cf8,color:#ffffff
    classDef analyst fill:#064e3b,stroke:#34d399,color:#ffffff
    classDef intelligence fill:#78350f,stroke:#fbbf24,color:#ffffff

    class A,B,C,D,K endpoint
    class E agent
    class F,G,H siem
    class I,J,M analyst
    class L intelligence

    style ENDPOINT fill:#111827,stroke:#475569,color:#ffffff
    style SIEM fill:#111827,stroke:#818cf8,color:#ffffff
```

## Project Roadmap

| Lab | Topic | Status |
|---|---|---|
| 01 | [Authentication Monitoring](01-Authentication-Monitoring/) | Completed |
| 02 | [File Integrity Monitoring](02-File-Integrity-Monitoring/) | Completed |
| 03 | [Sysmon Process Monitoring](03-Sysmon-Process-Monitoring/) | Completed |
| 04 | [Suspicious PowerShell Activity](04-Suspicious-PowerShell-Activity/) | Completed |
| 05 | [Network Monitoring and Threat Investigation](05-Network-Monitoring/) | Completed |
| 06 | [Malware Detection and Threat Intelligence](06-Malware-Detection-and-Threat-Intelligence/) | Completed |
| 07 | [Brute Force Detection and Investigation](07-Brute-Force-Detection/) | Completed |
| 08 | Custom Wazuh Detection Rules | Planned |
| 09 | MITRE ATT&CK Threat Analysis | Planned |
| 10 | Incident Response Investigation | Planned |

## Completed Labs

### Lab 01 — Authentication Monitoring

- Windows authentication event monitoring.
- Failed authentication detection.
- Windows Security Event ID 4625 analysis.
- Investigation of authentication failure codes.
- Wazuh alert analysis and classification.

[View Lab 01](01-Authentication-Monitoring/)

### Lab 02 — File Integrity Monitoring

- File creation, modification, and deletion monitoring.
- Real-time file integrity monitoring.
- Who-data auditing.
- Identification of responsible users and processes.
- File hash and content change analysis.

[View Lab 02](02-File-Integrity-Monitoring/)

### Lab 03 — Sysmon Process Monitoring

- Sysmon installation and configuration.
- Process creation monitoring using Event ID 1.
- Parent-child process investigation.
- Account discovery activity detection.
- SHA-256 hash verification.
- MITRE ATT&CK technique analysis.

[View Lab 03](03-Sysmon-Process-Monitoring/)

### Lab 04 — Suspicious PowerShell Activity

- PowerShell Script Block Logging (Event ID 4104).
- PowerShell Module Logging (Event ID 4103).
- Base64 encoding and decoding activity investigation.
- Encoded PowerShell command detection.
- PowerShell download activity investigation.
- Correlation between PowerShell, Sysmon, and FIM events.
- Wazuh archive analysis.
- Investigation of legitimate administrative activity and detection limitations.

[View Lab 04](04-Suspicious-PowerShell-Activity/)

### Lab 05 — Network Monitoring and Threat Investigation

- Sysmon network connection monitoring (Event ID 3).
- DNS query monitoring (Event ID 22).
- DNS resolution and TCP connectivity testing.
- Source and destination IP address analysis.
- Network protocol and port investigation.
- Process correlation using Process IDs and Process GUIDs.
- Wazuh archive and built-in detection rule analysis.
- IP address ownership and ASN investigation.
- Threat intelligence enrichment using VirusTotal and IPinfo.
- Investigation of shared CDN infrastructure and reputation limitations.

[View Lab 05](05-Network-Monitoring/)

### Lab 06 — Malware Detection and Threat Intelligence

- Microsoft Defender Antivirus integration with Wazuh.
- Safe malware detection simulation using EICAR.
- Malware detection and remediation event analysis (Event IDs 1116 and 1117).
- High-severity malware alert investigation.
- Detection and remediation correlation using Detection IDs.
- PowerShell download activity investigation.
- File Integrity Monitoring validation and visibility gap investigation.
- Quarantine and remediation verification.
- File reputation and hash-based threat intelligence analysis using VirusTotal.
- Incident timeline reconstruction.
- Incident classification as a Benign True Positive.

[View Lab 06](06-Malware-Detection-and-Threat-Intelligence/)

### Lab 07 — Brute Force Detection and Investigation

- Windows account lockout policy analysis.
- Controlled authentication failure simulation.
- Windows Security Event ID 4625 investigation.
- Individual authentication failure detection using Wazuh rule 60122.
- Built-in correlation rule analysis.
- Brute-force detection using Wazuh rule 60204.
- Investigation of correlation frequency, timeframe, and source IP grouping.
- Authentication attack timeline reconstruction.
- Successful authentication investigation using Event ID 4624.
- Account lockout investigation using Event ID 4740.
- Validation of SIEM findings against original Windows event logs.
- MITRE ATT&CK T1110 analysis.
- Evidence-based incident classification.
- Distinction between detection accuracy, malicious intent, and observed impact.

[View Lab 07](07-Brute-Force-Detection/)

## Security Telemetry

| Source | Event ID | Description |
|---|---|---|
| Windows Security | 4624 | Successful authentication |
| Windows Security | 4625 | Failed authentication |
| Windows Security | 4740 | Account lockout |
| Sysmon | 1 | Process creation |
| Sysmon | 3 | Network connection |
| Sysmon | 22 | DNS query |
| PowerShell | 4103 | Module logging |
| PowerShell | 4104 | Script block logging |
| Microsoft Defender | 1116 | Threat detection |
| Microsoft Defender | 1117 | Remediation action |

These event types have been monitored or investigated throughout the project. Not every investigated event type necessarily produced a matching event or SIEM alert.

## MITRE ATT&CK Techniques

The following techniques have been examined through controlled simulations and Wazuh alert investigations.

| Technique ID | Technique |
|---|---|
| T1059.001 | PowerShell |
| T1087 | Account Discovery |
| T1082 | System Information Discovery |
| T1083 | File and Directory Discovery |
| T1140 | Deobfuscate/Decode Files or Information |
| T1070.004 | File Deletion |
| T1110 | Brute Force |

MITRE ATT&CK mappings are evaluated against the actual observed behavior rather than automatically accepted as evidence of malicious activity.

## Skills Developed

### Security Operations

- SIEM monitoring and alert triage.
- Windows security event analysis.
- Endpoint security monitoring.
- Security incident classification.
- Incident timeline reconstruction.
- Evidence-based investigation and documentation.

### Threat Detection and Analysis

- Process tree investigation.
- Log collection and decoding.
- Cross-source event correlation.
- Authentication failure analysis.
- Brute-force detection.
- SIEM correlation rule analysis.
- MITRE ATT&CK technique analysis.
- Malware alert investigation.
- Remediation and quarantine verification.

### Network Security and Threat Intelligence

- Network traffic and DNS analysis.
- IP address ownership and ASN investigation.
- Threat intelligence enrichment.
- IP, domain, and file reputation analysis.
- Investigation of shared network infrastructure.

### Technical Skills

- Wazuh configuration and investigation.
- Microsoft Sysmon configuration.
- File integrity monitoring.
- PowerShell scripting and analysis.
- Linux command-line analysis.
- XML configuration and event filtering.
- JSON log analysis using jq.
- SHA-256 hash verification.

## Investigation Methodology

Each lab follows a structured security investigation process:

1. Configure and validate security telemetry.
2. Generate controlled security-related activity.
3. Identify relevant Windows, Sysmon, and endpoint security events.
4. Investigate Wazuh alerts and archived events.
5. Correlate timestamps, processes, users, and relevant indicators.
6. Analyze detection rules and MITRE ATT&CK mappings where applicable.
7. Enrich findings using external threat intelligence when relevant.
8. Investigate potential compromise and verify remediation when applicable.
9. Determine and classify the nature of the observed activity.
10. Document findings, evidence, and limitations.

## Key Lessons Learned

- Not every collected security event generates a SIEM alert.
- Missing dashboard alerts do not necessarily indicate failed log collection.
- Process GUIDs provide more reliable process correlation than Process IDs alone.
- Legitimate administrative tools can generate suspicious behavior alerts.
- Base64 encoding does not inherently indicate malicious activity.
- IP reputation alone is insufficient to determine whether network activity is malicious.
- Shared infrastructure can be associated with both legitimate and malicious activity.
- Detection rules and MITRE ATT&CK mappings require contextual validation.
- Comprehensive logging improves visibility but increases storage requirements and potential noise.
- A high-severity antivirus alert does not necessarily indicate an actual compromise.
- Antivirus detection ratios must be interpreted alongside file identity and operational context.
- Detection and remediation are separate stages of a security incident.
- Successful remediation should be independently verified.
- SIEM correlation can identify suspicious authentication patterns independently of account lockout.
- Correlation rules must be understood in terms of their frequency, timeframe, and grouping fields.
- Alert document counts do not necessarily represent unique underlying events.
- An unsuccessful attack can still represent malicious activity.
- Detection accuracy, attacker intent, and observed impact must be evaluated independently.
- Negative findings must be interpreted within the scope of available telemetry and the investigated time window.
- Security investigations must distinguish confirmed evidence from assumptions.

## Repository Documentation

Individual lab directories contain relevant investigation documentation, configuration files, commands, scripts, investigation queries, and supporting screenshots where applicable.

The repository is continuously expanded as new security monitoring and investigation scenarios are completed.

## Disclaimer

All security simulations are performed within a controlled and authorized home lab environment.

This project is intended exclusively for educational purposes, defensive cybersecurity research, and professional development.

No unauthorized systems are targeted.

## Author

Alexandre de Oliveira Silva

Computer Science Student | Cybersecurity

**Certifications:**

- CompTIA Security+
- ISC2 Certified in Cybersecurity (CC)

**Professional interests:** Security Operations, Threat Detection, Detection Engineering, Incident Response, and Cybersecurity Analysis.

[LinkedIn](https://www.linkedin.com/in/alexandre-de-oliveira-silva-8698943b3/)

[GitHub](https://github.com/Silvacy)
