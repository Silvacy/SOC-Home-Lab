# Lab 05 - Network Monitoring
# Controlled DNS and TCP connectivity testing

$Domain = "example.com"
$Port = 443

# Perform DNS resolution
Write-Host "`n[+] DNS Resolution"
Resolve-DnsName -Name $Domain -Type A

# Test TCP connectivity
Write-Host "`n[+] TCP Connection Test"
Test-NetConnection -ComputerName $Domain -Port $Port
