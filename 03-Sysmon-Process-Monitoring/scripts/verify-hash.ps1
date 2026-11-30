# SHA-256 executable hash verification
# SOC Home Lab - Lab 03

$path = "C:\Windows\System32\net1.exe"

$expected = "8489DB35375D890314EB8F7CD9E0CBD3866475F4E252865F00F649B0A02FD757"

$actual = (Get-FileHash -Path $path -Algorithm SHA256).Hash

Write-Host "File: $path"
Write-Host "Expected hash: $expected"
Write-Host "Actual hash:   $actual"

$actual -eq $expected
