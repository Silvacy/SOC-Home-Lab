# MITRE ATT&CK Detection Coverage Matrix

## Scope

- Endpoint: WINDOWS-PC
- SIEM: Wazuh
- Investigation date: December 11, 2026
- Observation window: Last 30 days
- Evidence: Historical alerts and controlled SOC home lab simulations

## Coverage Classifications

| Status | Definition |
|---|---|
| Validated | Specific controlled activity generated the expected detection |
| Observed | Mapped alerts exist without complete controlled validation |
| Mapping questionable | Examined evidence does not sufficiently support the assigned technique |
| Not tested | Detection capability has not been established |

## Observed Techniques

| Technique ID | Technique | Alerts | Status |
|---|---|---:|---|
| T1112 | Modify Registry | 951 | Observed |
| T1078 | Valid Accounts | 413 | Observed |
| T1070.004 | File Deletion | 399 | Observed |
| T1485 | Data Destruction | 314 | Observed |
| T1565.001 | Stored Data Manipulation | 262 | Observed |
| T1087 | Account Discovery | 172 | Validated |
| T1059.003 | Windows Command Shell | 163 | Observed |
| T1059.001 | PowerShell | 105 | Validated |
| T1484 | Domain or Tenant Policy Modification | 99 | Mapping questionable |
| T1098 | Account Manipulation | 88 | Observed |
| T1082 | System Information Discovery | 87 | Observed |
| T1546.011 | Application Shimming | 31 | Observed |
| T1531 | Account Access Removal | 24 | Mapping questionable |
| T1055 | Process Injection | 18 | Observed |
| T1543.003 | Windows Service | 13 | Observed |
| T1057 | Process Discovery | 8 | Observed |
| T1083 | File and Directory Discovery | 6 | Mapping questionable |
| T1021.006 | Windows Remote Management | 4 | Observed |
| T1562.004 | Disable or Modify System Firewall | 4 | Observed |
| T1119 | Automated Collection | 4 | Observed |
| T1562.001 | Disable or Modify Tools | 3 | Observed |
| T1110 | Brute Force | 2 | Validated |
| T1529 | System Shutdown/Reboot | 2 | Observed |
| T1140 | Deobfuscate/Decode Files or Information | 1 | Observed |
| T1560 | Archive Collected Data | 1 | Observed |

Technique names reflect the Wazuh framework and associated MITRE ATT&CK terminology. The framework version may differ from the latest MITRE ATT&CK release.

## Selected Untested Techniques

| Technique ID | Technique | Observed mapped alerts | Status |
|---|---|---:|---|
| T1003 | OS Credential Dumping | 0 | Not tested |
| T1110.003 | Password Spraying | 0 | Not tested |

## Validated Detection Evidence

| Technique | Tested behavior | Supporting lab |
|---|---|---|
| T1087 | Local account enumeration | [Lab 03](../../03-Sysmon-Process-Monitoring/) |
| T1059.001 | PowerShell execution and monitoring | [Lab 04](../../04-Suspicious-PowerShell-Activity/) |
| T1110 | Repeated authentication failures | [Lab 07](../../07-Brute-Force-Detection/) |
| T1110 | Custom authentication correlation | [Lab 08](../../08-Custom-Wazuh-Detection-Rules/) |

Validation applies to specific tested behaviors rather than every possible implementation of a technique.

## Questionable Technique Mappings

| Technique | Rule ID | Observed behavior | Assessment |
|---|---:|---|---|
| T1484 | 67028 | Special privileges assigned to a new logon | Domain policy modification was not established |
| T1531 | 60122 | Failed authentication | Account access removal was not established |
| T1083 | 91819 | PowerShell environment variable enumeration | File and directory discovery was not established |

These assessments apply to the specific investigated events, not necessarily every alert associated with the listed techniques.

## Tactic Distribution

| Tactic | Alert associations |
|---|---:|
| Defense Evasion | 1575 |
| Impact | 602 |
| Privilege Escalation | 574 |
| Persistence | 545 |
| Initial Access | 413 |
| Discovery | 273 |
| Execution | 268 |
| Collection | 5 |
| Lateral Movement | 4 |
| Credential Access | 2 |
| Exfiltration | 0 |
| Resource Development | 0 |
| Reconnaissance | 0 |
| Command and Control | 0 |

## Coverage Summary

| Classification | Observed techniques |
|---|---:|
| Validated | 3 |
| Observed | 19 |
| Mapping questionable | 3 |
| Total observed | 25 |

The two selected untested techniques are not included in the total observed technique count.

## Recommended Improvements

| Priority | Improvement |
|---|---|
| High | Resolve endpoint and SIEM timestamp discrepancies |
| High | Review questionable MITRE ATT&CK mappings |
| Medium | Improve registry modification process attribution |
| Medium | Validate password spraying detection |
| Medium | Evaluate credential dumping detection in an isolated environment |
| Medium | Evaluate Command and Control detection coverage |
| Medium | Evaluate outbound data transfer monitoring |

Priorities represent proposed improvements for this laboratory environment rather than a formal organizational risk assessment.

## Limitations

- Observed alerts do not establish comprehensive technique coverage.
- Zero alerts do not prove the absence of detection capabilities.
- Alert counts do not represent unique security incidents.
- Individual alerts may contain multiple technique mappings.
- Only selected behaviors were independently investigated.
- Coverage classifications are based on available laboratory evidence.

## Conclusion

The observed MITRE ATT&CK distribution provides a useful baseline for evaluating detection capabilities and identifying future validation opportunities.

Detection coverage should be evaluated through controlled testing and contextual investigation rather than relying exclusively on the number of mapped alerts.
