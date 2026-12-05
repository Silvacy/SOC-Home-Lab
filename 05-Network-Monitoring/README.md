# Lab 05 — Network Monitoring and Threat Investigation

## Overview

This lab focuses on monitoring DNS queries and network connections on a Windows endpoint using Sysmon and Wazuh. The investigation includes event collection validation, process correlation, detection rule analysis, and external threat intelligence enrichment.

## Objectives

- Configure Sysmon network and DNS monitoring.
- Investigate outbound TCP connections.
- Validate network event collection in Wazuh.
- Correlate process creation, DNS queries, and network connections.
- Investigate default Wazuh detection rules.
- Perform IP and domain reputation analysis.
- Classify network activity based on collected evidence.

## Environment

| Component | Technology |
|---|---|
| Endpoint | Windows 11 |
| SIEM | Wazuh |
| Endpoint monitoring | Sysmon v15.22 |
| Sysmon schema | 4.91 |
| Scripting | Windows PowerShell 5.1 |
| Virtualization | VirtualBox |
| Threat intelligence | VirusTotal and IPinfo |
| Log analysis | jq and Wazuh Logtest |

## 1. Sysmon Configuration

The existing Sysmon configuration was extended to include network connections and DNS queries while preserving process creation monitoring and SHA256 hashing.

| Event ID | Description |
|---|---|
| 1 | Process creation |
| 3 | Network connection |
| 16 | Configuration change |
| 22 | DNS query |

The updated configuration was successfully applied and validated through Sysmon Event ID 16.

Configuration file: [sysmon-config.xml](configuration/sysmon-config.xml)

## 2. DNS Monitoring

A controlled DNS lookup was performed using PowerShell against example.com.

The query returned two IPv4 addresses:

- 104.20.23.154
- 172.66.147.243

Sysmon Event ID 22 recorded the query, originating process, process identifier, query status, and returned addresses.

![Sysmon DNS query](screenshots/sysmon-dns-query-event.png)

## 3. Network Connection Monitoring

A controlled TCP connectivity test was performed against example.com on port 443.

The connection succeeded and generated Sysmon Event ID 3.

| Field | Observed value |
|---|---|
| Process | powershell.exe |
| Process ID | 6960 |
| Source IP | 192.168.0.5 |
| Source port | 53335 |
| Destination IP | 104.20.23.154 |
| Destination port | 443 |
| Protocol | TCP |
| Initiated | True |

The event confirmed an outbound TCP connection initiated by PowerShell. The connectivity test did not establish that an HTTPS application session or data transfer occurred.

![Network connection event](screenshots/sysmon-network-connection-event.png)

## 4. Wazuh Event Collection

The DNS and network connection events did not appear in the Wazuh alerts dashboard.

To distinguish event collection from alert generation, JSON archiving was temporarily enabled on the Wazuh manager.

Archived events were investigated using jq through the following file:

`/var/ossec/logs/archives/archives.json`

Both DNS and network connection events were successfully located in the archives.

![DNS archive validation](screenshots/wazuh-dns-archive-validation.png)

![Network archive validation](screenshots/wazuh-network-archive-validation.png)

This confirmed that the events were generated, forwarded, received, and decoded successfully, despite the absence of corresponding dashboard alerts.

## 5. Detection Rule Investigation

The default Wazuh ruleset was examined to investigate the absence of alerts.

| Rule ID | Level | Description |
|---|---:|---|
| 61605 | 0 | Sysmon network connection classification |
| 61650 | 0 | Sysmon DNS query classification |
| 92101 | 0 | PowerShell communicating over TCP |
| 92102 | 6 | PowerShell connection to port 135 |
| 92105 | 3 | Possible suspicious access to Windows administrative shares |
| 92107 | 4 | Suspicious scripting-related TCP activity |
| 92110 | 4 | WinRM network activity |

Relevant ruleset files:

- 0595-win-sysmon_rules.xml
- 0810-sysmon_id_3.xml

Level 0 rules provide a possible explanation for why ordinary network activity did not generate visible alerts.

Wazuh Logtest was also used to replay the original archived network event. Event decoding was successful, but the final rule match was not confirmed.

No default detection rules were modified.

## 6. Process Correlation

Sysmon Event IDs 1, 22, and 3 were correlated using their shared ProcessGuid.

**Process ancestry:** explorer.exe → powershell.exe

| Property | Value |
|---|---|
| Process ID | 6960 |
| Parent process ID | 32012 |
| Parent executable | explorer.exe |
| Integrity level | High |
| Hash algorithm | SHA256 |

![Process creation correlation](screenshots/network-process-correlation.png)

### Activity Timeline

December 5, 2026 — UTC

| Time | Event ID | Activity |
|---|---:|---|
| 10:56:04 | 1 | PowerShell process creation |
| 13:19:43 | 22 | DNS query for example.com |
| 14:12:04 | 3 | TCP connection to 104.20.23.154:443 |

The matching ProcessGuid confirmed that all three events originated from the same process instance.

However, the time difference between the DNS query and the network connection prevents establishing direct causation between these two events.

## 7. Threat Intelligence Investigation

The destination IP and domain were investigated using reverse DNS, IPinfo, and VirusTotal.

### IP Analysis

| Indicator | Result |
|---|---|
| IP address | 104.20.23.154 |
| ASN | AS13335 |
| Organization | Cloudflare, Inc. |
| Anycast | True |
| Reverse DNS | No record returned |
| VirusTotal detections | 0/92 |
| Community score | -2 |

VirusTotal also displayed historical DNS associations and communicating files, including files flagged by security vendors.

These associations were not considered sufficient evidence of endpoint compromise because the IP belongs to shared infrastructure.

### Domain Analysis

| Indicator | Result |
|---|---|
| Domain | example.com |
| VirusTotal detections | 0/92 |
| Community score | +31 |
| Registration | Reserved by IANA |
| Purpose | Documentation and testing |

Reputation results represent a point-in-time assessment and do not guarantee that an observable is safe.

## 8. Investigation Conclusion

| Category | Assessment |
|---|---|
| Classification | Benign activity |
| Severity | Informational |
| Confidence | High |
| Activity | Authorized connectivity testing |
| Containment required | No |

The investigated network activity was consistent with a controlled connectivity test. Process ancestry, endpoint telemetry, and external threat intelligence supported this assessment.

No evidence of compromise was identified within the investigated activity.

## 9. Key Findings

- Event collection does not necessarily result in alert generation.
- ProcessGuid provides reliable process-instance correlation.
- DNS and network events provide complementary investigation context.
- Shared infrastructure can have both legitimate and malicious associations.
- Threat intelligence must be evaluated alongside endpoint evidence.
- A successful TCP connection does not establish application-layer activity.
- Temporal and process correlation do not automatically establish causation.

## Skills Demonstrated

- Network security monitoring
- DNS and TCP analysis
- Windows Event Viewer and XML filtering
- Sysmon configuration
- SIEM log analysis
- JSON log investigation
- Wazuh detection rule analysis
- Process ancestry investigation
- Threat intelligence enrichment
- Security event triage and classification

## References

- [Microsoft Sysmon Documentation](https://learn.microsoft.com/en-us/sysinternals/downloads/sysmon)
- [Wazuh Event Logging](https://documentation.wazuh.com/current/user-manual/manager/event-logging.html)
- [VirusTotal IP Report](https://www.virustotal.com/gui/ip-address/104.20.23.154)
- [VirusTotal Domain Report](https://www.virustotal.com/gui/domain/example.com)
- [IPinfo](https://ipinfo.io/)
