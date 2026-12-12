# Lab 10 — Incident Response Investigation

## Overview

This lab demonstrates an end-to-end Security Operations Center (SOC) investigation involving a simulated endpoint compromise.

A controlled sequence of suspicious authentication, PowerShell execution, file modification, network communication, and antivirus detection activities was generated on a Windows endpoint monitored by Wazuh.

The investigation focused on alert triage, cross-source event correlation, incident timeline reconstruction, evidence-based classification, containment, eradication, and recovery.

## Objectives

- Investigate high-severity security alerts.
- Correlate authentication sessions with process execution.
- Analyze encoded PowerShell commands safely.
- Investigate filesystem modifications and verify file hashes.
- Correlate DNS queries and network connections using Process GUIDs.
- Investigate malware detection and remediation.
- Identify SIEM visibility limitations.
- Assess incident scope and potential impact.
- Perform containment, eradication, and recovery.
- Produce a structured incident response report.

## Environment

| Component | Technology |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Endpoint monitoring | Wazuh Agent |
| Process and network telemetry | Microsoft Sysmon |
| Antivirus | Microsoft Defender |
| File monitoring | Wazuh FIM with Who-data |
| Endpoint investigation | Windows Event Viewer |
| Command-line analysis | PowerShell |
| Threat framework | MITRE ATT&CK |

## Incident Summary

| Attribute | Value |
|---|---|
| Incident ID | SOC-2026-001 |
| Date | December 12, 2026 |
| Endpoint | WINDOWS-PC |
| Investigated account | SOC-TestUser |
| Scenario | Simulated endpoint compromise |
| Initial triage priority | High |
| Maximum Wazuh alert level | 12 |
| Final classification | Benign True Positive |
| Status | Closed — Authorized simulation |

## Investigation Workflow

1. Controlled incident simulation.
2. Initial alert triage.
3. Authentication investigation.
4. User session and process correlation.
5. PowerShell payload analysis.
6. File integrity investigation.
7. Network activity investigation.
8. Malware detection and remediation analysis.
9. Monitoring infrastructure assessment.
10. Incident scope assessment.
11. Containment, eradication, and recovery.

## Key Findings

- Three consecutive authentication failures triggered custom Wazuh correlation rule 100101.
- Successful authentication was correlated with encoded PowerShell execution through the Windows Logon ID.
- The encoded payload was safely decoded and identified as harmless.
- File modifications were attributed to the parent PowerShell process through Who-data monitoring.
- Independent SHA-256 verification confirmed that the modified file matched the hash recorded by Wazuh FIM.
- DNS and outbound HTTPS activity were correlated using Sysmon Process GUIDs.
- Microsoft Defender successfully quarantined the EICAR test file in approximately 24.59 seconds.
- PowerShell and network events were recovered directly from endpoint logs when corresponding Wazuh alerts could not be located.
- Temporary Wazuh agent buffer saturation was identified and its automatic recovery confirmed.
- No direct administrative group membership was observed for the test account.

## Selected Evidence

### Initial Alert Triage

![Initial alert triage](screenshots/initial-alert-triage.png)

### Authentication Investigation

![Authentication timeline](screenshots/authentication-incident-timeline.png)

### Encoded PowerShell Investigation

![Encoded PowerShell investigation](screenshots/encoded-powershell-investigation.png)

### Payload Analysis

![PowerShell payload analysis](screenshots/powershell-payload-analysis.png)

### File Integrity Investigation

![File modification investigation](screenshots/file-modification-investigation.png)

### Network Investigation

![Network investigation](screenshots/incident-network-investigation.png)

### Malware Remediation

![Malware remediation verification](screenshots/malware-remediation-verification.png)

### Monitoring Infrastructure Investigation

![Agent buffer recovery](screenshots/agent-buffer-recovery-timeline.png)

## Incident Response

Containment was performed by disabling the temporary test account and checking for remaining sessions.

Eradication involved removing the simulated incident file and temporary account.

Recovery checks included Microsoft Defender protection status, active threat status, and Wazuh agent availability.

The final cleanup and recovery checks were reported as completed by the analyst.

## Investigation Limitations

- Some endpoint events were not visible in Wazuh Threat Hunting.
- Temporary agent buffer saturation introduced a potential telemetry completeness concern.
- The cause of the missing SIEM alerts was not conclusively established.
- Some unrelated account-management alerts were not individually investigated.
- The investigation was limited to a single monitored endpoint.

## Documentation

- [Full Incident Response Report](reports/incident-response-report.md)
- [Incident Timeline](analysis/incident-timeline.md)
- [Indicators and Observables](analysis/indicators-and-observables.md)
- [Wazuh Investigation Queries](queries/wazuh-queries.txt)
- [Windows Event Viewer Queries](queries/windows-event-queries.xml)
- [Supporting Screenshots](screenshots/)

## Conclusion

The investigation demonstrated the importance of correlating multiple telemetry sources rather than relying exclusively on individual SIEM alerts.

The simulated suspicious activities were correctly detected and investigated. No malicious compromise was established within the scope of the available evidence.

The incident was classified as a Benign True Positive because the detected activities were real but intentionally generated within an authorized laboratory environment.

## Disclaimer

All activities were performed within an authorized home lab environment for defensive cybersecurity education and professional development.
