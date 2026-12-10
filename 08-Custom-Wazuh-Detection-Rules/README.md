# Lab 08 — Custom Wazuh Detection Rules

## Overview

This lab focuses on detection engineering through the development, validation, deployment, and investigation of custom Wazuh detection rules.

Two custom rules were developed to identify failed authentication attempts targeting a monitored Windows account and escalate repeated failures into a higher-severity brute-force alert.

## Objectives

- Understand Wazuh rule inheritance.
- Develop custom XML detection rules.
- Validate and deploy custom rules.
- Perform positive and negative detection testing.
- Implement frequency-based event correlation.
- Map suspicious behavior to MITRE ATT&CK.
- Evaluate detection limitations and false-positive risks.

## Environment

| Component | Technology |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Manager | Linux VM |
| Virtualization | VirtualBox |
| Log source | Windows Security Event Log |
| Monitored account | SOC-TestUser |
| Event decoder | windows_eventchannel |

## 1. Custom Rule Development

The default local rules file was backed up before modification.

Configuration path:

`/var/ossec/etc/rules/local_rules.xml`

The custom rules were designed using Wazuh's existing Windows authentication rule hierarchy.

```mermaid
flowchart TD
    A["60000 - Windows base rule"] --> B["60001 - Security channel"]
    B --> C["60104 - Audit failure"]
    C --> D["60105 - Windows logon failure"]
    D --> E["60122 - Unknown user or bad password"]
    E --> F["100100 - Monitored account failure"]
    F -->|Frequency-based correlation| G["100101 - Repeated authentication failures"]
```

### Custom Rules

| Rule ID | Level | Detection |
|---|---:|---|
| 100100 | 8 | Failed authentication targeting SOC-TestUser |
| 100101 | 12 | Repeated authentication failures targeting the monitored account |

The correlation rule was configured with:

- Frequency: 3 matching events.
- Timeframe: 120 seconds.
- Correlation field: target username.
- MITRE ATT&CK technique: T1110 — Brute Force.

![Custom rules configuration](screenshots/custom-rules-configuration.png)

The complete custom configuration is available in [local_rules.xml](configuration/local_rules.xml).

## 2. Configuration Validation

The Wazuh analysis engine configuration was validated using:

```bash
/var/ossec/bin/wazuh-analysisd -t
echo $?
```

Initial XML syntax errors were identified and corrected. The final validation returned exit code 0.

The Wazuh manager was restarted, and its service status was verified as active.

## 3. Synthetic Event Testing

An initial synthetic Windows authentication event was submitted to `wazuh-logtest`.

Although the JSON fields were successfully extracted, the event matched generic rule 1002 instead of the custom detection.

Investigation revealed that the synthetic event was processed by the generic JSON decoder, while the Windows base rule 60000 requires the `windows_eventchannel` decoder.

The testing approach was therefore changed to real endpoint-generated Windows authentication events.

## 4. Positive Detection Test

An incorrect password was entered for the temporary monitored account.

Wazuh successfully generated the following alert:

| Attribute | Value |
|---|---|
| Rule ID | 100100 |
| Severity | 8 |
| Event ID | 4625 |
| Target account | SOC-TestUser |
| Logon type | 2 |
| Source IP | 127.0.0.1 |
| Substatus | 0xC000006A |
| Decoder | windows_eventchannel |

The dynamic alert description correctly displayed the monitored username.

![Positive detection test](screenshots/custom-rule-positive-test.png)

**Result: Passed.**

## 5. Negative Detection Test

An authentication failure was generated outside the monitored account.

The resulting alert matched built-in rule 60122 at severity level 5 rather than custom rule 100100.

| Detection | Rule ID | Level |
|---|---|---:|
| Monitored account failure | 100100 | 8 |
| General authentication failure | 60122 | 5 |

![Negative detection test](screenshots/custom-rule-negative-test.png)

The observed results support account selectivity, although the target username was not populated in the available built-in alert table.

## 6. Successful Authentication Test

Successful authentication events were generated for SOC-TestUser.

Three Event ID 4624 alerts were observed, all matching built-in rule 60118 at severity level 3.

The custom failed-authentication rule did not trigger for these events.

![Successful authentication test](screenshots/custom-rule-successful-logon-test.png)

**Result: Passed.**

## 7. Custom Correlation Testing

Repeated incorrect passwords were entered for the monitored account.

Wazuh successfully generated a higher-severity correlation alert.

| Attribute | Value |
|---|---|
| Rule ID | 100101 |
| Severity | 12 |
| Configured frequency | 3 |
| Configured timeframe | 120 seconds |
| Target account | SOC-TestUser |
| MITRE technique | T1110 — Brute Force |
| MITRE tactic | Credential Access |
| Previous event output | Present |

![Custom correlation alert](screenshots/custom-correlation-alert.png)

**Result: Passed.**

## 8. Detection Timeline

The original Windows event timestamps were used to reconstruct the final authentication sequence.

All timestamps below are in UTC.

| Timestamp | Event Record ID | Rule ID | Severity |
|---|---:|---:|---:|
| 14:51:30.585 | 5163262 | 100100 | 8 |
| 14:51:32.519 | 5163264 | 100100 | 8 |
| 14:51:34.509 | 5163266 | 100101 | 12 |

Three consecutive authentication failures occurred within approximately 3.92 seconds, with the third event matching the custom correlation rule.

![Correlation timeline](screenshots/custom-correlation-timeline.png)

The timeline demonstrates successful escalation from individual authentication alerts to a correlated brute-force detection.

## 9. MITRE ATT&CK Mapping

| Technique ID | Technique | Tactic |
|---|---|---|
| T1110 | Brute Force | Credential Access |

The mapping represents the suspicious behavior detected by the correlation rule. It does not independently establish malicious intent.

Reference: https://attack.mitre.org/techniques/T1110/

## 10. Detection Evaluation

### False-Positive Considerations

A threshold of three authentication failures within 120 seconds may generate alerts from legitimate users entering incorrect passwords or automated services using outdated credentials.

Production thresholds should be tuned according to normal authentication behavior, account sensitivity, and organizational requirements.

### Correlation Strategy

Username-based correlation can help identify repeated attempts targeting the same account even when source IP addresses vary, within the applicable correlation scope.

However, this strategy may not identify password spraying against multiple accounts.

Combining username-based and source-IP-based detection can improve coverage.

### Incident Classification

**Classification: Benign True Positive**

The rules correctly detected the intended authentication behavior. However, the activity was intentionally generated as part of an authorized lab exercise.

Alert severity alone does not establish malicious intent or successful account compromise.

## 11. Troubleshooting and Limitations

- Initial XML syntax errors were corrected before deployment.
- Synthetic Logtest input used the generic JSON decoder and did not match the Windows rule hierarchy.
- An initial correlation test produced no recent Windows authentication events. A subsequent controlled test confirmed event generation and collection.
- Timestamp discrepancies between Windows events and Wazuh alert timestamps were observed and remain unresolved.
- Event Record IDs and original Windows timestamps were used to correlate evidence.
- The complete correlation history was not independently reconstructed from all raw events.
- The correlation rule was tested on a single endpoint and monitored account.
- The configured threshold was selected for laboratory testing and has not been validated for production use.
- Correlation behavior outside the configured timeframe and across multiple endpoints was not tested.

## 12. Cleanup

The temporary SOC-TestUser account was designated for removal after testing.

The custom detection rules were retained as part of the lab configuration.

## Skills Demonstrated

- Detection engineering
- Wazuh rule development
- XML configuration
- Regular expressions
- Rule inheritance
- Frequency-based event correlation
- Windows authentication monitoring
- Positive and negative detection testing
- SIEM troubleshooting
- MITRE ATT&CK mapping
- Detection tuning
- Security incident classification

## Conclusion

This lab demonstrated the development and end-to-end validation of custom Wazuh detection rules.

Individual authentication failures targeting a monitored account were detected and repeated failures successfully escalated into a higher-severity correlation alert.

The exercise also demonstrated the importance of decoder compatibility, configuration validation, detection selectivity, troubleshooting, and distinguishing suspicious behavior from confirmed malicious activity.
