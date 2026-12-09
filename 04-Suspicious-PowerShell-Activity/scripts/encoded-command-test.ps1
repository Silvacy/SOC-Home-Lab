# Authorized encoded PowerShell simulation

# Define a harmless command
$command = "Write-Output 'SOC-LAB04-ENCODED-TEST'"

# Encode the command using UTF-16LE and Base64
$encoded = [Convert]::ToBase64String(
    [Text.Encoding]::Unicode.GetBytes($command)
)

# Display the encoded command
Write-Output "Encoded command:"
Write-Output $encoded

# Decode without executing
Write-Output "Decoded command:"

[Text.Encoding]::Unicode.GetString(
    [Convert]::FromBase64String($encoded)
)

# Execute the known harmless encoded command
powershell.exe -NoProfile -EncodedCommand $encoded
