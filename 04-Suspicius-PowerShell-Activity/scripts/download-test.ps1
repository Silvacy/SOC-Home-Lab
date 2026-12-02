# Authorized PowerShell download simulation

$destination = "C:\SOC-Lab\download-test2.txt"

# Verify the monitored directory exists
if (-not (Test-Path "C:\SOC-Lab")) {
    throw "Monitored directory does not exist."
}

# Prevent overwriting existing evidence
if (Test-Path $destination) {
    throw "Destination file already exists."
}

# Download harmless HTML content
Invoke-WebRequest `
    -Uri "https://example.com/" `
    -OutFile $destination `
    -UseBasicParsing

# Verify the downloaded file
Get-Item $destination
Get-Content $destination
