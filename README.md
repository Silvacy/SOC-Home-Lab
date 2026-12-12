# SOC Home Lab

![Project Status](https://img.shields.io/badge/Project-Completed-success)
![Labs](https://img.shields.io/badge/Labs-10%2F10-success)
![SIEM](https://img.shields.io/badge/SIEM-Wazuh-blue)
![Platform](https://img.shields.io/badge/Endpoint-Windows%2011-blue)
![Framework](https://img.shields.io/badge/Framework-MITRE%20ATT%26CK-red)

## Overview

This project documents the development of a Security Operations Center (SOC) home lab focused on security monitoring, threat detection, detection engineering, threat intelligence, and incident response.

The environment uses a Windows endpoint monitored by Wazuh SIEM, Microsoft Sysmon, Microsoft Defender Antivirus, and native Windows security logging.

Through ten progressively structured practical labs, the project demonstrates security telemetry configuration, alert investigation, custom detection development, cross-source event correlation, and end-to-end incident response.

**Project status: 10/10 practical labs completed (100%).**

## Project Highlights

- Developed and validated custom Wazuh authentication detection and correlation rules.
- Investigated authentication failures, successful logons, and brute-force activity.
- Correlated Windows authentication sessions with Sysmon process execution.
- Safely decoded and analyzed encoded PowerShell commands.
- Investigated filesystem modifications using Who-data monitoring and SHA-256 verification.
- Correlated DNS and network connections using Sysmon Process GUIDs.
- Investigated Microsoft Defender malware detection and quarantine using EICAR.
- Evaluated MITRE ATT&CK mappings against actual event evidence.
- Identified SIEM visibility gaps and investigated agent buffer saturation.
- Completed an end-to-end incident response investigation, including containment, eradication, and recovery.

## Lab Architecture

| Component | Technology |
|---|---|
| Monitored endpoint | Windows 11 |
| Virtualization | Oracle VirtualBox |
| SIEM | Wazuh |
| Endpoint monitoring | Wazuh Agent |
| Process and network telemetry | Microsoft Sysmon |
| Antivirus | Microsoft Defender Antivirus |
| Malware simulation | EICAR |
| Event analysis | Windows Event Viewer |
| Command-line analysis | PowerShell, Linux, jq |
| Threat intelligence | VirusTotal, IPinfo |
| Threat framework | MITRE ATT&CK |
| Detection engineering | Wazuh XML Rules, PCRE2 |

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
        N("Built-in & Custom Detection Rules")

        N --> F
        F --> G --> H
    end

    E -->|Event Forwarding| F
    H --> I("SOC Analyst")
    I --> J("Alert Triage & Investigation")
    L("VirusTotal & IPinfo") -->|Threat Intelligence| J
    J --> M("Incident Classification")
    M --> O("Containment, Eradication & Recovery")
    O --> P("Incident Reporting")

    classDef endpoint fill:#172554,stroke:#60a5fa,color:#ffffff
    classDef agent fill:#164e63,stroke:#22d3ee,color:#ffffff
    classDef siem fill:#312e81,stroke:#818cf8,color:#ffffff
    classDef analyst fill:#064e3b,stroke:#34d399,color:#ffffff
    classDef intelligence fill:#78350f,stroke:#fbbf24,color:#ffffff

    class A,B,C,D,K endpoint
    class E agent
    class F,G,H,N siem
    class I,J,M,O,P analyst
    class L intelligence

    style ENDPOINT fill:#111827,stroke:#475569,color:#ffffff
    style SIEM fill:#111827,stroke:#818cf8,color:#ffffff
```

## Completed Labs

| Lab | Topic | Key Skills | Status |
|---|---|---|---|
| 01 | [Authentication Monitoring](01-Authentication-Monitoring/) | Windows Security logs, authentication analysis | Completed |
| 02 | [File Integrity Monitoring](02-File-Integrity-Monitoring/) | FIM, Who-data, file hashes | Completed |
| 03 | [Sysmon Process Monitoring](03-Sysmon-Process-Monitoring/) | Process trees, executable analysis | Completed |
| 04 | [Suspicious PowerShell Activity](04-Suspicious-PowerShell-Activity/) | Script block logging, event correlation | Completed |
| 05 | [Network Monitoring and Threat Investigation](05-Network-Monitoring/) | DNS, network telemetry, threat intelligence | Completed |
| 06 | [Malware Detection and Threat Intelligence](06-Malware-Detection-and-Threat-Intelligence/) | Defender, EICAR, quarantine verification | Completed |
| 07 | [Brute Force Detection and Investigation](07-Brute-Force-Detection/) | Authentication correlation, timeline analysis | Completed |
| 08 | [Custom Wazuh Detection Rules](08-Custom-Wazuh-Detection-Rules/) | Detection engineering, XML, PCRE2 | Completed |
| 09 | [MITRE ATT&CK Threat Analysis](09-MITRE-ATTACK-Threat-Analysis/) | Technique validation, detection coverage | Completed |
| 10 | [Incident Response Investigation](10-Incident-Response-Investigation/) | End-to-end incident investigation and response | Completed |

## Featured Project — Incident Response Investigation

### Incident SOC-2026-001

The final lab combines the monitoring, detection, and investigation capabilities developed throughout the project into a single incident response scenario.

| Attribute | Result |
|---|---|
| Scenario | Simulated endpoint compromise |
| Endpoint | Windows 11 |
| Maximum alert severity | 12 |
| Authentication correlation | Validated |
| User session correlation | Validated |
| PowerShell payload analysis | Completed |
| File integrity verification | SHA-256 match |
| Network process correlation | Process GUID match |
| EICAR remediation | Successful |
| Remediation interval | Approximately 24.59 seconds |
| Final classification | Benign True Positive |

The investigation also identified SIEM alert visibility gaps, temporary agent buffer saturation, and limitations in interpreting high-severity detections without supporting context.

### Investigation Workflow

```mermaid
flowchart TD
    A["Initial Alert Triage"] --> B["Authentication Investigation"]
    B --> C["Session and Process Correlation"]
    C --> D["PowerShell Payload Analysis"]
    C --> E["File Integrity Investigation"]
    C --> F["DNS and Network Investigation"]
    D --> G["Evidence Correlation"]
    E --> G
    F --> G
    H["Defender Detection and Remediation"] --> G
    G --> I["Timeline and Scope Assessment"]
    I --> J["Containment"]
    J --> K["Eradication"]
    K --> L["Recovery"]
    L --> M["Incident Classification and Reporting"]
```

![Incident alert triage](10-Incident-Response-Investigation/screenshots/initial-alert-triage.png)

### Investigation Documentation

- [Lab 10 Overview](10-Incident-Response-Investigation/)
- [Full Incident Response Report](10-Incident-Response-Investigation/reports/incident-response-report.md)
- [Incident Timeline](10-Incident-Response-Investigation/analysis/incident-timeline.md)
- [Indicators and Observables](10-Incident-Response-Investigation/analysis/indicators-and-observables.md)
- [Investigation Queries](10-Incident-Response-Investigation/queries/)

## Detection Engineering

Two custom Wazuh detection rules were developed and validated using real Windows authentication telemetry.

| Rule ID | Severity | Detection |
|---|---:|---|
| 100100 | 8 | Failed authentication targeting a monitored account |
| 100101 | 12 | Repeated authentication failures targeting a monitored account |

The correlation rule was configured to detect three matching authentication failures within 120 seconds, grouped by target username.

During Lab 08, three consecutive authentication failures occurred within approximately 3.92 seconds, with the third event generating the higher-severity correlation alert.

The custom correlation rule was successfully triggered again during the final incident response simulation.

### Detection Engineering Methodology

- Analyze built-in detection rules and inheritance.
- Develop custom XML detection logic.
- Apply PCRE2 field matching.
- Configure frequency-based event correlation.
- Validate configuration syntax.
- Investigate decoder compatibility.
- Perform positive and negative detection testing.
- Validate detections using real endpoint-generated telemetry.
- Assess false-positive risks and tuning requirements.

[View Custom Detection Configuration](08-Custom-Wazuh-Detection-Rules/configuration/local_rules.xml)

## Security Telemetry

| Source | Event ID | Description |
|---|---|---|
| Windows Security | 4624 | Successful authentication |
| Windows Security | 4625 | Failed authentication |
| Windows Security | 4672 | Special privileges assigned to new logon |
| Windows Security | 4720 | Account creation |
| Windows Security | 4725 | Account disabled |
| Windows Security | 4726 | Account deletion |
| Windows Security | 4732 | Local security group membership change |
| Windows Security | 4740 | Account lockout |
| Sysmon | 1 | Process creation |
| Sysmon | 3 | Network connection |
| Sysmon | 22 | DNS query |
| PowerShell | 4103 | Module logging |
| PowerShell | 4104 | Script block logging |
| Microsoft Defender | 1116 | Threat detection |
| Microsoft Defender | 1117 | Remediation action |

These event types were monitored, investigated, or queried throughout the project.

Not every event type necessarily produced a matching event or indexed SIEM alert.

## MITRE ATT&CK Analysis

Lab 09 examined the Wazuh MITRE ATT&CK framework and identified alert associations across 25 techniques and subtechniques within 10 tactics for the monitored endpoint and selected time range.

Technique mappings were evaluated against the actual event evidence rather than automatically interpreted as successful attacks.

Selected techniques examined throughout the project include:

| Technique ID | Technique |
|---|---|
| T1110 | Brute Force |
| T1078 | Valid Accounts |
| T1059.001 | PowerShell |
| T1087 | Account Discovery |
| T1082 | System Information Discovery |
| T1057 | Process Discovery |
| T1112 | Modify Registry |
| T1565.001 | Stored Data Manipulation |
| T1484 | Domain or Tenant Policy Modification |
| T1531 | Account Access Removal |
| T1055 | Process Injection |
| T1546.011 | Application Shimming |

Observed mappings do not independently establish validated detection coverage or malicious activity.

[View MITRE ATT&CK Investigation](09-MITRE-ATTACK-Threat-Analysis/)

## Skills Developed

### Security Operations

- SIEM monitoring and alert triage.
- Windows security event analysis.
- Endpoint security monitoring.
- Incident classification and prioritization.
- Evidence-based investigation.
- Incident timeline reconstruction.
- Scope and impact assessment.

### Threat Detection and Analysis

- Authentication and brute-force investigation.
- Process tree and user session correlation.
- Encoded PowerShell payload analysis.
- File integrity and executable hash verification.
- Malware detection and remediation analysis.
- Cross-source telemetry correlation.
- MITRE ATT&CK mapping validation.

### Detection Engineering

- Custom Wazuh detection rule development.
- XML and PCRE2 configuration.
- Rule inheritance and decoder analysis.
- Frequency-based event correlation.
- Positive and negative detection testing.
- Detection validation and tuning considerations.

### Network Security and Threat Intelligence

- DNS and network connection investigation.
- Process GUID correlation.
- IP ownership and ASN investigation.
- Domain, IP, and file reputation analysis.
- Shared infrastructure investigation.

### Incident Response

- Initial alert triage.
- Evidence collection and correlation.
- Incident scope assessment.
- Containment procedures.
- Eradication and recovery.
- Incident response reporting.
- Identification of monitoring limitations.

### Technical Skills

- Wazuh administration and investigation.
- Microsoft Sysmon configuration.
- PowerShell scripting and analysis.
- Windows Event Viewer XML filtering.
- Linux command-line analysis.
- JSON log analysis using jq.
- SHA-256 hash verification.
- Git and GitHub documentation.

## Investigation Methodology

The project follows an evidence-driven security investigation methodology:

1. Configure and validate security telemetry.
2. Generate controlled security-related activity.
3. Identify relevant endpoint events and SIEM alerts.
4. Correlate timestamps, processes, users, and sessions.
5. Analyze detection rules and technique mappings.
6. Investigate original endpoint logs when SIEM visibility is incomplete.
7. Enrich relevant observables with threat intelligence.
8. Assess detection accuracy, intent, and potential impact.
9. Perform and verify response actions where applicable.
10. Document findings, evidence, and investigation limitations.

## Key Lessons Learned

- Alert severity is not equivalent to incident severity.
- Successful authentication following repeated failures does not independently prove compromise.
- Not every collected security event generates an indexed SIEM alert.
- Missing alerts do not necessarily indicate collection failure.
- Process GUIDs provide more reliable process correlation than Process IDs alone.
- Encoded PowerShell commands require contextual payload analysis.
- Legitimate administrative tools can generate suspicious behavior alerts.
- IP reputation must be evaluated alongside infrastructure ownership and operational context.
- MITRE ATT&CK mappings require validation against actual observed behavior.
- Detection rule syntax validation does not guarantee correct detection behavior.
- Correlation thresholds and grouping fields influence detection accuracy.
- Original endpoint timestamps and SIEM alert timestamps may differ.
- Agent buffer saturation can introduce telemetry completeness concerns.
- Containment, eradication, and recovery serve distinct incident response objectives.
- Detection accuracy, malicious intent, and observed impact must be assessed independently.
- Negative findings must be interpreted within the scope of available telemetry.
- Investigation conclusions must distinguish confirmed evidence from assumptions.

## Repository Documentation

Each lab directory contains relevant investigation documentation, configurations, scripts, queries, and supporting screenshots where applicable.

The ten-lab project is complete and provides a foundation for future security operations, detection engineering, and incident response projects.

## Disclaimer

All security simulations were performed within a controlled and authorized home lab environment.

This project is intended exclusively for educational purposes, defensive cybersecurity research, and professional development.

No unauthorized systems were targeted.

## Author

Alexandre de Oliveira Silva

Computer Science Student | Cybersecurity

**Certifications:**

- CompTIA Security+
- ISC2 Certified in Cybersecurity (CC)

**Professional interests:** Security Operations, Threat Detection, Detection Engineering, Incident Response, and Cybersecurity Analysis.

[LinkedIn](https://www.linkedin.com/in/alexandre-de-oliveira-silva-8698943b3/)

[GitHub](https://github.com/Silvacy)# SOC Home Lab

## Overview

This project documents the development of a Security Operations Center (SOC) home lab focused on security monitoring, threat detection, detection engineering, log analysis, and incident investigation.

The environment simulates real-world SOC activities using a Windows endpoint monitored by Wazuh SIEM, Sysmon, Microsoft Defender Antivirus, and native Windows security logging.

The primary objective is to develop practical cybersecurity skills through controlled security simulations, telemetry analysis, custom detection rule development, event correlation, threat intelligence enrichment, and security incident investigation.

**Current progress: 8/10 labs completed (80%)**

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
| Detection engineering | Wazuh XML Rules, PCRE2 |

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
        N("Built-in & Custom Detection Rules")

        N --> F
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
    class F,G,H,N siem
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
| 08 | [Custom Wazuh Detection Rules](08-Custom-Wazuh-Detection-Rules/) | Completed |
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

### Lab 08 — Custom Wazuh Detection Rules

- Development of custom XML detection rules.
- Investigation of Wazuh rule inheritance and decoder requirements.
- Configuration backup, syntax validation, and rule deployment.
- Account-specific authentication failure detection using custom rule 100100.
- PCRE2 regular expressions and dynamic alert descriptions.
- Positive and negative detection testing.
- Investigation of synthetic event testing limitations using Wazuh Logtest.
- End-to-end detection validation using real Windows authentication events.
- Frequency-based authentication correlation using custom rule 100101.
- Username-based event correlation.
- Custom alert severity escalation from level 8 to level 12.
- MITRE ATT&CK T1110 mapping.
- Detection timeline reconstruction using original Windows timestamps and Event Record IDs.
- False-positive risk assessment and detection tuning considerations.
- Troubleshooting of event generation and timestamp discrepancies.

[View Lab 08](08-Custom-Wazuh-Detection-Rules/)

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

## Custom Detection Rules

The following custom Wazuh rules were developed and tested using real Windows authentication telemetry.

| Rule ID | Severity | Detection |
|---|---:|---|
| 100100 | 8 | Failed authentication targeting a monitored account |
| 100101 | 12 | Repeated authentication failures targeting a monitored account |

The correlation rule was configured to detect three matching authentication failures within 120 seconds, grouped by target username.

During controlled testing, three consecutive authentication failures occurred within approximately 3.92 seconds, with the third event generating the higher-severity correlation alert.

These rules were designed for laboratory testing. Production thresholds and correlation behavior require additional validation and tuning.

[View Custom Detection Configuration](08-Custom-Wazuh-Detection-Rules/configuration/local_rules.xml)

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

### Detection Engineering

- Custom Wazuh detection rule development.
- XML rule configuration.
- Rule inheritance and parent-child rule analysis.
- PCRE2 regular expressions.
- Dynamic alert descriptions.
- Frequency-based event correlation.
- Account-specific detection logic.
- Positive and negative detection testing.
- Configuration validation and deployment.
- Decoder compatibility troubleshooting.
- False-positive assessment and detection tuning considerations.
- Custom MITRE ATT&CK mapping.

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
- Wazuh Logtest and configuration validation.

## Investigation Methodology

Each lab follows a structured security investigation process:

1. Configure and validate security telemetry.
2. Generate controlled security-related activity.
3. Identify relevant Windows, Sysmon, and endpoint security events.
4. Investigate Wazuh alerts and archived events.
5. Correlate timestamps, processes, users, and relevant indicators.
6. Analyze detection rules and MITRE ATT&CK mappings where applicable.
7. Develop and validate custom detection logic when required.
8. Enrich findings using external threat intelligence when relevant.
9. Investigate potential compromise and verify remediation when applicable.
10. Determine and classify the nature of the observed activity.
11. Document findings, evidence, and limitations.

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
- Valid detection rule syntax does not guarantee correct detection behavior.
- Decoder compatibility and rule inheritance are essential for successful rule matching.
- Positive and negative testing help evaluate detection accuracy and selectivity.
- Real endpoint-generated telemetry can validate the complete detection pipeline.
- Low correlation thresholds may increase false positives and alert fatigue.
- Username-based and source-IP-based correlation provide complementary detection coverage.
- Original event timestamps and Event Record IDs can support investigation when SIEM timestamp discrepancies occur.
- Laboratory detection rules require additional validation before production deployment.

## Repository Documentation

Individual lab directories contain relevant investigation documentation, configuration files, commands, scripts, investigation queries, and supporting screenshots where applicable.

The repository is continuously expanded as new security monitoring, detection engineering, and investigation scenarios are completed.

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
