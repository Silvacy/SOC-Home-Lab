# Lab 07 — Brute Force Detection and Investigation

## Overview

This lab demonstrates the detection, correlation, and investigation of repeated Windows authentication failures using Wazuh SIEM.

A controlled brute-force simulation was performed against a temporary local Windows account to evaluate authentication monitoring, correlation rules, and incident investigation procedures.

## Objectives

- Generate controlled authentication failures.
- Investigate Windows Security Event ID 4625.
- Analyze individual authentication failure alerts.
- Trigger Wazuh's built-in brute-force correlation rule.
- Reconstruct the authentication attack timeline.
- Investigate potential successful authentication and account lockout.
- Classify the incident based on available evidence.

## Environment

| Component | Description |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Virtualization | Oracle VirtualBox |
| Log source | Windows Security Event Log |
| Agent | WINDOWS-PC |
| Test account | SOC-TestUser |
| Investigation tools | Wazuh Dashboard, Event Viewer, PowerShell |

## 1. Account Lockout Policy

The Windows account lockout policy was examined using:

```powershell
net accounts
```

The following settings were identified:

| Policy | Value |
|---|---|
| Account lockout threshold | 10 failed attempts |
| Account lockout duration | 10 minutes |
| Lockout observation window | 10 minutes |

A temporary, non-administrative local account named `SOC-TestUser` was created for the simulation.

## 2. Authentication Failure Simulation

Repeated incorrect passwords were entered through the Windows interactive sign-in interface.

Windows generated Security Event ID 4625, indicating failed authentication.

The following fields were identified:

| Field | Value |
|---|---|
| Event ID | 4625 |
| Target username | SOC-TestUser |
| Logon type | 2 — Interactive |
| Status | 0xC000006D |
| Substatus | 0xC000006A |
| Source IP | 127.0.0.1 |
| Caller process | svchost.exe |
| Authentication package | Negotiate |

The status and substatus indicated an authentication failure caused by an incorrect password.

![Windows failed logon](screenshots/windows-failed-logon.png)

Windows also introduced authentication delays during repeated failed attempts, demonstrating the presence of authentication throttling.

## 3. Individual Authentication Failure Detection

Wazuh successfully detected individual Windows authentication failures.

| Attribute | Value |
|---|---|
| Rule ID | 60122 |
| Severity level | 5 |
| Description | Logon Failure - Unknown user or bad password |
| Event ID | 4625 |

![Wazuh failed logon alert](screenshots/wazuh-failed-logon-alert.png)

The built-in rule was inspected on the Wazuh manager to understand its detection logic.

Although the individual rule included MITRE ATT&CK technique T1531 (Account Access Removal), an isolated incorrect password does not establish that this technique occurred.

This highlights the importance of validating automated MITRE ATT&CK mappings against the actual event context.

## 4. Brute Force Correlation

Additional authentication failures successfully triggered Wazuh's built-in correlation rule.

| Attribute | Value |
|---|---|
| Rule ID | 60204 |
| Severity level | 10 |
| Description | Multiple Windows Logon Failures |
| Frequency | 8 |
| Correlation timeframe | 240 seconds |
| Correlation field | win.eventdata.ipAddress |
| MITRE ATT&CK | T1110 — Brute Force |
| Tactic | Credential Access |

![Wazuh brute-force rule definition](screenshots/wazuh-brute-force-rule-definition.png)

![Brute force correlation alert](screenshots/brute-force-correlation-alert.png)

The rule correlates authentication failures originating from the same source IP address within a defined timeframe.

Unlike an individual authentication failure, the correlation alert identifies a repeated pattern of suspicious activity and assigns a higher severity level.

The correlation is based on source IP rather than target username, which should be considered when investigating alerts involving multiple accounts or shared IP addresses.

## 5. Attack Timeline

The following Wazuh query was used to reconstruct the authentication timeline:

```text
data.win.system.eventID: "4625" AND data.win.eventdata.targetUserName: "SOC-TestUser"
```

The investigation returned 15 alert documents:

- 14 individual authentication failure alerts.
- 1 brute-force correlation alert.

![Attack timeline](screenshots/brute-force-attack-timeline.png)

Selected events from the final testing sequence:

| Dashboard time | Rule ID | Activity |
|---|---|---|
| 08:36:49 | 60122 | Failed authentication |
| 08:36:51 | 60122 | Failed authentication |
| 08:36:55 | 60122 | Failed authentication |
| 08:36:58 | 60122 | Failed authentication |
| 08:37:21 | 60122 | Failed authentication |
| 08:37:21 | 60122 | Failed authentication |
| 08:39:22 | 60204 | Brute-force correlation |
| 08:39:24 | 60122 | Failed authentication |

The final testing sequence lasted approximately two minutes and thirty-four seconds.

Alert document counts should not automatically be interpreted as counts of unique authentication attempts, since correlation alerts can contain information from underlying events.

## 6. Successful Authentication Investigation

To determine whether the activity resulted in successful authentication, Event ID 4624 was investigated.

Wazuh query:

```text
data.win.system.eventID: "4624" AND data.win.eventdata.targetUserName: "SOC-TestUser"
```

No matching alerts were found within the investigated 24-hour period.

The original Windows Security Event Log was also examined using Event Viewer.

No matching successful authentication events were identified.

This additional verification was necessary because the absence of a SIEM alert does not necessarily indicate the absence of an underlying event.

## 7. Account Lockout Investigation

Windows Security Event ID 4740 was investigated to determine whether the account had been locked.

Wazuh query:

```text
data.win.system.eventID: "4740" AND data.win.eventdata.targetUserName: "SOC-TestUser"
```

No matching account lockout events were identified in either Wazuh or Windows Event Viewer.

The investigation demonstrated that SIEM correlation can detect repeated authentication failures independently of an observed operating system account lockout.

## 8. Incident Classification

| Attribute | Assessment |
|---|---|
| Incident type | Repeated authentication failures |
| Detection | True Positive |
| Final classification | Benign True Positive |
| Severity | Wazuh level 10 |
| Successful authentication | No evidence identified |
| Account lockout | No evidence identified |
| Observed impact | No evidence of unauthorized account access |

Based solely on the available authentication telemetry, the intent behind the activity could not be conclusively determined.

The absence of successful authentication does not exclude malicious intent.

After confirming that the activity was part of an authorized security testing exercise, the incident was classified as a Benign True Positive.

## 9. Recommended Response

For a similar incident in a production environment:

- Investigate the originating endpoint and source IP address.
- Contact the affected account owner.
- Determine whether the activity was authorized.
- Search for successful authentication following repeated failures.
- Investigate whether additional accounts were targeted.
- Escalate and apply appropriate containment measures if malicious activity is confirmed.

No further incident remediation was required for this authorized simulation.

## 10. Limitations

- The simulation originated locally rather than from an external attacker.
- Only one test account was intentionally targeted.
- Distributed brute-force and password spraying scenarios were not tested.
- The correlation rule groups failures by source IP address rather than username.
- Negative authentication findings are limited to the available logs and investigated time window.

## 11. Cleanup

The temporary test account was removed after completing the investigation.

```powershell
net user SOC-TestUser /delete
```

## Skills Demonstrated

- Windows authentication monitoring
- Windows Security Event Log analysis
- Wazuh SIEM investigation
- Correlation rule analysis
- Brute-force detection
- Attack timeline reconstruction
- MITRE ATT&CK analysis
- Incident triage and classification
- Evidence-based security investigation

## Conclusion

This lab successfully demonstrated the detection and investigation of repeated Windows authentication failures using Wazuh.

Individual authentication failures were correlated into a higher-severity brute-force alert, demonstrating how SIEM correlation improves the identification of suspicious behavioral patterns.

The investigation also highlighted the importance of validating detection results against original event logs and distinguishing between detection accuracy, attacker intent, and observed impact.
