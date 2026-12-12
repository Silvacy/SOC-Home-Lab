# Incident Response Report — SOC-2026-001

## 1. Incident Information

| Attribute | Details |
|---|---|
| Incident ID | SOC-2026-001 |
| Incident date | December 12, 2026 |
| Analyst | Alexandre de Oliveira Silva |
| Affected endpoint | WINDOWS-PC |
| Investigated account | SOC-TestUser |
| Incident category | Simulated endpoint compromise |
| Initial triage priority | High |
| Maximum alert level | 12 |
| Final classification | Benign True Positive |
| Status | Closed — Authorized simulation |
| Time standard | UTC |

## 2. Executive Summary

A controlled endpoint compromise scenario was investigated using Wazuh SIEM, Microsoft Sysmon, Windows Security logs, PowerShell Operational logs, File Integrity Monitoring, and Microsoft Defender Antivirus.

The investigation identified repeated authentication failures followed by successful interactive authentication, encoded PowerShell execution, filesystem modifications, external network communication, and antivirus detection.

Cross-source correlation established relationships between the authenticated user, PowerShell processes, file modifications, DNS queries, and outbound network connections.

The encoded PowerShell payload was identified as harmless. Microsoft Defender successfully quarantined the EICAR antivirus test file, with remediation independently verified on the endpoint.

The investigation also identified temporary Wazuh agent buffer saturation and limitations in SIEM alert visibility.

The simulated activities were authorized. No malicious compromise was established within the investigated scope.

## 3. Initial Alert Triage

A Wazuh query targeting alerts with severity levels of 10 or higher returned 41 results within the selected 24-hour period.

These results included both incident-related detections and unrelated system activity.

| Rule ID | Level | Detection |
|---|---:|---|
| 100101 | 12 | Repeated authentication failures targeting monitored account |
| 92057 | 12 | Encoded PowerShell execution |
| 62123 | 12 | Microsoft Defender malware detection |
| 61640 | 12 | Suspicious explorer.exe activity |
| 92058 | 12 | Application Compatibility Database launched |
| 204 | 12 | Agent event queue flooded |
| 61110 | 10 | Multiple system error events |
| 23505 | 10 | Visual Studio Code vulnerability alert |

Alert severity was used to prioritize investigation rather than automatically determine incident severity.

Evidence: [Initial alert triage](../screenshots/initial-alert-triage.png)

## 4. Authentication Investigation

Three consecutive failed authentication attempts targeting SOC-TestUser triggered custom Wazuh rule 100101.

The authentication sequence contained four failed authentication alerts and two successful authentication alerts within the examined period.

Three failures occurred before the first successful authentication, with an additional failure recorded later.

### Correlation Alert

| Field | Value |
|---|---|
| Event ID | 4625 |
| Rule ID | 100101 |
| Severity | 12 |
| Target account | SOC-TestUser |
| Source IP | 127.0.0.1 |
| Logon type | 2 — Interactive |
| Status | 0xc000006d |
| Substatus | 0xc000006a |
| Correlation threshold | 3 |
| Configured timeframe | 120 seconds |
| Event Record ID | 5412242 |

The authentication substatus indicated an incorrect password.

The source IP and logon type supported local interactive authentication rather than a remote network logon.

### Successful Authentication

| Field | Value |
|---|---|
| Event ID | 4624 |
| Event Record ID | 5412246 |
| Logon ID | 0x836dea6 |
| Account | SOC-TestUser |
| Logon type | 2 |
| Original event time | 10:38:32.705 UTC |
| Wazuh rule | 60118 |
| Severity | 3 |

The first investigated successful authentication occurred approximately 3.84 seconds after the correlated authentication failure.

This sequence justified further investigation but did not independently establish account compromise.

No account lockout alert was observed in the examined authentication results.

Evidence:

- [Authentication correlation alert](../screenshots/authentication-correlation-alert.png)
- [Authentication timeline](../screenshots/authentication-incident-timeline.png)
- [Successful authentication investigation](../screenshots/successful-authentication-investigation.png)

## 5. Process and PowerShell Investigation

Wazuh rule 92057 identified encoded PowerShell execution.

Sysmon process creation telemetry was correlated with the successful authentication event using the Windows Logon ID.

| Field | Value |
|---|---|
| Executing account | SOC-TestUser |
| Process | powershell.exe |
| Process ID | 26892 |
| Parent process | powershell.exe |
| Parent Process ID | 300 |
| Logon ID | 0x836dea6 |
| Integrity level | Medium |
| Event ID | Sysmon 1 |
| Event Record ID | 1047510 |
| Process creation time | 10:46:50.269 UTC |
| Wazuh rule | 92057 |
| Severity | 12 |

The matching Logon ID established that the encoded PowerShell process belonged to the investigated authenticated session.

### Payload Analysis

The Base64 payload was extracted from the process command line and decoded as UTF-16LE text without executing it.

Recovered command:

`Write-Output "SOC-2026-001"`

The payload displayed a harmless test string.

Independent investigation of the Windows PowerShell Operational channel recovered Event ID 4104 containing the decoded script.

The corresponding script block was not located through the Wazuh alert query.

The encoded PowerShell detection was classified as a Benign True Positive.

Evidence:

- [Encoded PowerShell investigation](../screenshots/encoded-powershell-investigation.png)
- [Payload analysis](../screenshots/powershell-payload-analysis.png)
- [Script block correlation](../screenshots/powershell-scriptblock-correlation.png)

## 6. File Integrity Investigation

The monitored file was:

`C:\SOC-Lab\incident-001.txt`

Wazuh detected both file creation and modification.

| Attribute | Finding |
|---|---|
| Creation rule | 554 |
| Modification rule | 550 |
| Monitoring mode | Who-data |
| Responsible account | SOC-TestUser |
| Responsible process | powershell.exe |
| Responsible PID | 300 |
| Original size | 35 bytes |
| Modified size | 64 bytes |

The modified file's SHA-256 hash was independently calculated and compared with the Wazuh FIM record.

The comparison returned True.

The file modification was attributed to PID 300 rather than the encoded PowerShell child process, PID 26892.

This distinction demonstrated the importance of process-level attribution when reconstructing activity.

Evidence:

- [File integrity timeline](../screenshots/file-integrity-timeline.png)
- [File modification investigation](../screenshots/file-modification-investigation.png)
- [File hash verification](../screenshots/incident-file-hash-verification.png)

## 7. Network Investigation

The original Sysmon logs contained DNS and network connection events associated with PowerShell PID 300.

The corresponding Wazuh alert queries returned no results.

### DNS Resolution

| Attribute | Value |
|---|---|
| Event ID | 22 |
| Domain | example.com |
| Timestamp | 10:51:51.958 UTC |
| Query status | 0 — Successful |
| Process | powershell.exe |
| PID | 300 |

Observed IPv4 addresses:

- 172.66.147.243
- 104.20.23.154

Observed IPv6 addresses:

- 2606:4700:10::6814:179a
- 2606:4700:10::ac42:93f3

### Outbound Connection

| Attribute | Value |
|---|---|
| Event ID | 3 |
| Timestamp | 10:52:41.609 UTC |
| Destination IP | 172.66.147.243 |
| Destination port | 443 |
| Protocol | TCP |
| Initiated | True |
| Process ID | 300 |

The Process GUID matched the parent PowerShell process identified during the encoded command investigation.

The destination IP also matched an address returned by the earlier DNS query.

The activity was consistent with the authorized HTTPS request to example.com.

Additional network activity was identified by the analyst as related to the EICAR download.

No new external reputation assessment was performed during this lab. No evidence establishing command-and-control communication or data exfiltration was identified.

Evidence:

- [DNS investigation](../screenshots/incident-dns-investigation.png)
- [Network investigation](../screenshots/incident-network-investigation.png)

## 8. Malware Detection and Remediation

Microsoft Defender detected the EICAR antivirus test file.

| Attribute | Value |
|---|---|
| Threat name | Virus:DOS/EICAR_Test_File |
| Threat ID | 2147519003 |
| File | C:\SOC-Lab\eicar.com.txt |
| Associated process | powershell.exe |
| Detection source | Real-Time Protection |
| Detection event | 1116 |
| Detection rule | 62123 |
| Detection severity | 12 |
| Remediation event | 1117 |
| Remediation rule | 62124 |
| Remediation action | Quarantine |
| CleaningActionID | 2 |
| ActionSuccess | True |
| Error code | 0 |

Detection timestamp: 10:54:34.001 UTC.

Remediation timestamp: 10:54:58.593 UTC.

Remediation interval: approximately 24.59 seconds.

Independent verification confirmed that the file was no longer present at its original path.

The detection and remediation were correlated using the threat identity, affected path, process, timestamps, and endpoint remediation record.

An exact Detection ID match between the two expanded Wazuh alerts was not independently documented.

The EICAR file is a harmless antivirus test artifact. No actual malicious payload execution was established.

Evidence:

- [Malware incident timeline](../screenshots/malware-incident-timeline.png)
- [Malware detection](../screenshots/malware-detection-investigation.png)
- [Malware remediation](../screenshots/malware-remediation-investigation.png)
- [Remediation verification](../screenshots/malware-remediation-verification.png)

## 9. Additional Alert Investigation

### Suspicious Explorer Activity

Wazuh rule 61640 identified suspicious explorer.exe activity.

The underlying Sysmon event recorded process creation involving a DcomLaunch service parent.

The executable path, parent service, and COM-related arguments were consistent with legitimate Windows Explorer activation.

The event predated the simulated incident according to its original source timestamp.

Process injection was not established.

Classification: Likely benign activity, outside the simulated incident.

### Application Compatibility Database

Wazuh rule 92058 identified execution of sdbinst.exe.

The process was associated with the legitimate Program Compatibility Assistant Service.

The observed command line did not identify an explicit custom compatibility database path.

The original event timestamp predated the simulated incident.

Malicious persistence through application shimming was not established.

Classification: Likely benign activity, outside the simulated incident.

### Agent Buffer Saturation

The Wazuh agent generated four buffer status alerts.

| Time (UTC, rounded) | Rule | Status |
|---|---|---|
| 10:31:25 | 202 | Buffer 90% full |
| 10:31:26 | 203 | Buffer full |
| 10:31:40 | 204 | Buffer flooded |
| 10:32:57 | 205 | Normal load restored |

The buffer recovered automatically after approximately 91–92 seconds.

Recovery occurred before the main simulated authentication activity.

The investigation did not establish that the flooding caused the missing PowerShell or Sysmon alerts.

Evidence:

- [Explorer alert investigation](../screenshots/explorer-alert-investigation.png)
- [Application shimming investigation](../screenshots/application-shimming-investigation.png)
- [Agent flooding alert](../screenshots/agent-telemetry-limitation.png)
- [Buffer recovery timeline](../screenshots/agent-buffer-recovery-timeline.png)

## 10. MITRE ATT&CK Assessment

| Technique | Name | Assessment |
|---|---|---|
| T1110 | Brute Force | Controlled authentication failure simulation |
| T1078 | Valid Accounts | Successful authentication observed |
| T1059.001 | PowerShell | Process and script block execution validated |
| T1087.001 | Local Account Discovery | Simulated |
| T1033 | System Owner/User Discovery | Simulated |
| T1069.001 | Local Groups | Simulated |
| T1082 | System Information Discovery | Simulated |
| T1057 | Process Discovery | Simulated |
| T1049 | System Network Connections Discovery | Simulated |
| T1565.001 | Stored Data Manipulation | Controlled file modification |
| T1055 | Process Injection | Not established by the examined alert |
| T1546.011 | Application Shimming | Likely legitimate compatibility activity |

Technique mappings were evaluated against the observed behavior.

Simulated activity does not necessarily represent independently validated detection coverage for every listed technique.

## 11. Scope and Impact Assessment

The principal investigated activity involved one Windows endpoint and one temporary local account.

The test account was not observed in the local Administrators group.

A Wazuh search for additions to the local Administrators group returned no results.

The broader account-management query returned 22 alerts. These alerts were not individually validated in full.

| Potential impact | Assessment |
|---|---|
| Unauthorized account compromise | Not established |
| Administrative privilege escalation | Not established |
| Malicious payload execution | Not established |
| Malicious persistence | Not established |
| Command-and-control activity | Not established |
| Data exfiltration | Not established |
| Lateral movement | Not established |
| Antivirus remediation | Successful for the test artifact |
| Monitoring completeness | Limited by identified visibility gaps |

These findings are limited to the examined endpoint, time range, and available telemetry.

Evidence: [Account management investigation](../screenshots/account-management-investigation.png)

## 12. Containment

The temporary account was disabled to prevent further authentication.

Existing sessions were checked, with termination prescribed for any remaining test-account sessions.

Full endpoint network isolation was not performed because the activity was authorized and limited to the home lab.

Containment was reported as completed by the analyst.

## 13. Eradication and Recovery

The following cleanup and recovery actions were performed or checked as part of the laboratory procedure:

- Removal of the simulated incident file.
- Removal of the temporary test account.
- Verification of account and file removal.
- Investigation of account and file deletion telemetry.
- Verification of Microsoft Defender protection status.
- Verification of active threat status.
- Verification of Wazuh agent availability.

Completion was reported by the analyst. Individual final command outputs were not independently retained in the investigation record.

The custom Wazuh detection rules were retained for future laboratory testing.

## 14. Investigation Limitations

- PowerShell Event 4104 and Sysmon Events 3 and 22 were found on the endpoint but not through the corresponding Wazuh alert searches.
- The absence of indexed alerts does not establish a collection failure.
- Temporary agent buffer saturation introduced a potential event-loss concern.
- The root cause of the visibility gaps was not conclusively established.
- Historical events appeared in later Wazuh alert results, emphasizing the need to distinguish source and alert timestamps.
- Not all unrelated high-severity or account-management alerts were fully investigated.
- No packet capture was analyzed to determine network payload contents.
- Final cleanup command outputs were not independently preserved.
- The investigation did not establish comprehensive absence of compromise outside its defined scope.

## 15. Recommendations

1. Review Wazuh event collection, decoding, and alerting behavior for PowerShell and Sysmon telemetry.
2. Evaluate archived event visibility and retention requirements.
3. Monitor agent buffer utilization and recurring saturation.
4. Maintain reliable endpoint and SIEM time synchronization.
5. Review noisy detection rules against legitimate Windows behavior.
6. Validate MITRE ATT&CK mappings against actual event evidence.
7. Tune authentication correlation thresholds for production environments.
8. Preserve original event timestamps and process identifiers during investigations.
9. Expand future incident simulations to include additional endpoints and broader scope assessment.

## 16. Final Classification

Classification: Benign True Positive — Authorized Security Simulation.

The principal security detections accurately identified suspicious behaviors generated intentionally within the laboratory environment.

The investigation demonstrated successful authentication correlation, process analysis, payload decoding, file integrity verification, network correlation, antivirus remediation, and incident response procedures.

No malicious compromise was established within the available evidence and investigated scope.

Incident status: Closed — Simulation completed.
