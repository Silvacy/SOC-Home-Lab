# Lab 02 — File Integrity Monitoring with Wazuh

## Objective

Configure and validate File Integrity Monitoring (FIM) on a Windows endpoint to detect file creation, modification, deletion, and unauthorized changes.

## Environment

- Windows 11
- Wazuh SIEM
- Wazuh Agent
- PowerShell
- VirtualBox

## Initial Configuration

Created a dedicated directory for controlled testing:

`C:\SOC-Lab`

Configured the Wazuh agent to monitor the directory in real time.

## Test 01 — File Creation

Created a text file using PowerShell:

`Set-Content -Path "C:\SOC-Lab\test.txt" -Value "This is my first SOC FIM test"`

Wazuh successfully detected the file creation.

Rule ID: 554

## Test 02 — File Modification

Modified the existing file using PowerShell:

`Add-Content -Path "C:\SOC-Lab\test.txt" -Value "Unauthorized modification simulation"`

Investigated the resulting Wazuh alert.

Rule ID: 550

Rule Level: 7

### Observed Changes

| Attribute | Before | After |
|---|---|---|
| File size | 31 bytes | 69 bytes |
| MD5 | Original hash | Modified hash |
| SHA-1 | Original hash | Modified hash |
| SHA-256 | Original hash | Modified hash |
| Modification time | Original timestamp | Updated timestamp |

The alert demonstrated that changes to file contents result in different cryptographic hashes.

## Test 03 — Who-data Monitoring

Extended the FIM configuration to enable Who-data monitoring and content change reporting.

Performed another controlled file modification.

### Investigation Results

| Field | Observed result |
|---|---|
| Affected file | C:\SOC-Lab\test.txt |
| Responsible user | Local Windows user |
| Responsible process | powershell.exe |
| Modification time | Recorded |
| Content differences | Recorded |

The alert successfully identified the user and process responsible for the modification, as well as the added content.

## Test 04 — File Deletion

Deleted the test file using PowerShell:

`Remove-Item -Path "C:\SOC-Lab\test.txt"`

Investigated the resulting deletion alert and previously recorded file hash.

Expected Wazuh Rule ID: 553

## Detection Rules

| Rule ID | Description |
|---|---|
| 554 | File creation |
| 550 | File integrity modification |
| 553 | File deletion |

## Search Queries

All FIM alerts:

`rule.groups: "syscheck"`

File creation:

`rule.id: 554`

File modification:

`rule.id: 550`

File deletion:

`rule.id: 553`

## Security Considerations

Content change reporting may expose sensitive information. It was enabled only within a dedicated test directory.

File ownership does not necessarily identify the user responsible for a modification. Who-data monitoring provides additional attribution through auditing.

## Conclusion

Successfully configured and tested File Integrity Monitoring, real-time detection, user attribution, process attribution, cryptographic hash monitoring, and content change reporting.

All activities were performed in an authorized and controlled home lab environment.

## Skills Developed

- Wazuh configuration
- File Integrity Monitoring
- Windows auditing
- Endpoint security monitoring
- Cryptographic hash analysis
- Security alert investigation
- User and process attribution
- PowerShell
- Security event documentation

## Evidence

### 1. File Creation Detection

Wazuh detected the creation of a file within the monitored
directory using rule 554.

![File creation](screenshots/file-created.png)

### 2. File Modification and Integrity Analysis

Wazuh detected changes to the monitored file using rule 550.

The investigation included cryptographic hash comparison,
file attribute changes, Who-data monitoring, user attribution,
and process identification.

![File modification](screenshots/file-modified.png)

### 3. File Deletion Detection

Wazuh detected the deletion of the monitored file.
Previously recorded file hashes remained available
for investigation.

![File deletion](screenshots/file-deleted.png)
