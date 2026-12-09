# Enable PowerShell Script Block Logging

$scriptBlockPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging"

New-Item -Path $scriptBlockPath -Force

New-ItemProperty -Path $scriptBlockPath `
    -Name "EnableScriptBlockLogging" `
    -Value 1 `
    -PropertyType DWORD `
    -Force

# Enable PowerShell Module Logging

$modulePath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging"

New-Item -Path $modulePath -Force

New-ItemProperty -Path $modulePath `
    -Name "EnableModuleLogging" `
    -Value 1 `
    -PropertyType DWORD `
    -Force

# Configure logging for all modules

New-Item -Path "$modulePath\ModuleNames" -Force

New-ItemProperty -Path "$modulePath\ModuleNames" `
    -Name "*" `
    -Value "*" `
    -PropertyType String `
    -Force

# Refresh Group Policy

gpupdate /force
