# Indicators and Observables — SOC-2026-001

## Overview

The following observables were identified during the incident investigation.

They are associated with an authorized security simulation and should not automatically be treated as malicious indicators or added to production blocklists.

## Identity Observables

| Type | Value |
|---|---|
| Endpoint | WINDOWS-PC |
| Account | SOC-TestUser |
| Logon ID | 0x836dea6 |
| Authentication source | 127.0.0.1 |
| Logon type | 2 — Interactive |

## Process Observables

| Attribute | Value |
|---|---|
| Parent process | powershell.exe |
| Parent PID | 300 |
| Child process | powershell.exe |
| Child PID | 26892 |
| Child integrity level | Medium |
| Execution argument | -EncodedCommand |
| Decoded payload | Write-Output "SOC-2026-001" |

Process IDs are temporary identifiers and must be interpreted alongside timestamps, process lifetimes, and Process GUIDs.

## File Observables

| File | Classification |
|---|---|
| C:\SOC-Lab\incident-001.txt | Harmless simulated file modification |
| C:\SOC-Lab\eicar.com.txt | Authorized antivirus test artifact |

### File Integrity

The original and modified file hashes were recorded by Wazuh FIM.

Independent SHA-256 calculation confirmed that the current file matched the last recorded modification hash.

Evidence: [File hash verification](../screenshots/incident-file-hash-verification.png)

### Known EICAR Reference Hash

SHA-256:

275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f

This is the known reference hash of the standard EICAR test file, previously investigated in Lab 06.

It was not independently calculated from the quarantined file during this incident.

## Network Observables

| Type | Value | Context |
|---|---|---|
| Domain | example.com | Authorized HTTPS test |
| IPv4 | 172.66.147.243 | DNS resolution and observed connection |
| IPv4 | 104.20.23.154 | DNS resolution |
| IPv6 | 2606:4700:10::6814:179a | DNS resolution |
| IPv6 | 2606:4700:10::ac42:93f3 | DNS resolution |
| Destination port | 443 | HTTPS-related communication |
| Protocol | TCP | Observed outbound connection |
| Domain | secure.eicar.org | Authorized EICAR download destination |

## Detection Observables

| Rule ID | Detection |
|---|---|
| 100100 | Failed authentication targeting monitored account |
| 100101 | Repeated authentication failures |
| 60118 | Successful local authentication |
| 92057 | Encoded PowerShell execution |
| 554 | File creation |
| 550 | File modification |
| 62123 | Defender malware detection |
| 62124 | Defender remediation |
| 204 | Agent buffer flooding |
| 205 | Agent buffer recovery |

## Assessment

The identified observables support incident reconstruction and event correlation.

No observable was independently established as a malicious indicator requiring blocking.

The investigation demonstrates why contextual evidence is necessary before converting technical observables into actionable indicators of compromise.
