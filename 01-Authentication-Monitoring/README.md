# Lab 01 — Windows Authentication Monitoring

## Objective

Investigate Windows authentication failures using Wazuh SIEM and develop practical security alert triage skills.

## Environment

- Windows 11 endpoint
- Wazuh Agent
- Wazuh SIEM
- Windows Event Viewer
- VirtualBox

## Methodology

1. Connected a Windows endpoint to the Wazuh server.
2. Enabled Windows authentication failure auditing.
3. Generated a controlled failed authentication attempt.
4. Verified Windows Event ID 4625 in Event Viewer.
5. Located the corresponding security alert in Wazuh.
6. Investigated authentication details, source IP, logon type, and failure codes.

## Search Queries

Windows authentication failure:

`data.win.system.eventID: 4625`

Authentication failure alerts:

`rule.groups: "authentication_failed"`

## Alert Details

| Field | Value |
|---|---|
| Windows Event ID | 4625 |
| Wazuh Rule ID | 60122 |
| Rule Level | 5 |
| Source IP | 127.0.0.1 |
| Logon Type | 2 - Interactive |
| Status | 0xC000006D |
| Substatus | 0xC0000380 |
| Authentication Package | Negotiate |
| MITRE ATT&CK ID | T1531 |

## Investigation

The Windows endpoint generated a failed interactive authentication event. The loopback source address indicated local authentication activity.

The authentication substatus was consistent with an incorrect PIN. The target username was not available in the inspected fields.

Wazuh classified the event as an authentication failure and associated it with MITRE ATT&CK technique T1531.

However, the MITRE ATT&CK classification alone does not establish that an attack occurred.

## Conclusion

The event was consistent with authorized authentication testing in the home lab.

Classification: Benign true positive.

No remediation was required for the authorized test.

## Limitations

Repeated authentication failure correlation and brute-force detection were deferred to a future lab.

## Skills Developed

- Windows security event analysis
- Authentication monitoring
- SIEM search queries
- Alert triage
- Authentication failure code analysis
- MITRE ATT&CK interpretation
- Security investigation documentation
