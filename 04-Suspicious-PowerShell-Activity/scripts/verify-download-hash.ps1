# Independently verify the downloaded file hash

$path = "C:\SOC-Lab\download-test2.txt"

$expected = "25ddf2c883e0d1958ea971d279a7e4f0fd446724ee3db7db19dadabd4a62e484"

$actual = (Get-FileHash -Path $path -Algorithm SHA256).Hash

Write-Output "Expected: $expected"
Write-Output "Actual:   $actual"

if ($actual -eq $expected) {
    Write-Output "Hash verification: MATCH"
} else {
    Write-Output "Hash verification: MISMATCH"
}
