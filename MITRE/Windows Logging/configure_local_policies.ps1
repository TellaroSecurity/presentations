#Requires -RunAsAdministrator
# This script configures logging on a Windows host.  It enables script block logging,
# module logging (including all modules) and applies a recommended set of advanced
# audit policies.  It is designed for systems that are not joined to a domain and
# does not install any third‑party tools.
#
# You may need to set the PowerShell execution policy to run this script:
#   PowerShell.exe -ExecutionPolicy Bypass -File configure_local_policies.ps1
#
# Flags:
#   -all  Run all functions without user prompts.
#   -b    Enable PowerShell Script Block Logging.
#   -p    Enable PowerShell Module Logging.
#   -m    Enable PowerShell All Module Logging.
#   -a    Enable the recommended audit policies.

param (
    [switch]$all = $false,
    [switch]$b = $false,
    [switch]$p = $false,
    [switch]$m = $false,
    [switch]$a = $false
)

function Enable-PSScriptBlockLogging {
    $basePath = 'HKLM:\Software\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging'
    if (-not (Test-Path $basePath)) {
        $null = New-Item $basePath -Force
        New-ItemProperty $basePath -Name "EnableScriptBlockLogging" -PropertyType Dword
    }
    Set-ItemProperty $basePath -Name "EnableScriptBlockLogging" -Value "1"
}

function Enable-PSModuleLogging {
    $basePath = 'HKLM:\SOFTWARE\WOW6432Node\Policies\Microsoft\Windows\PowerShell\ModuleLogging'
    if (-not (Test-Path $basePath)) {
        $null = New-Item $basePath -Force
        New-ItemProperty $basePath -Name "EnableModuleLogging" -PropertyType Dword
    }
    Set-ItemProperty $basePath -Name "EnableModuleLogging" -Value "1"
}

function Enable-AllModuleLogging {
    $basePath = 'HKLM:\SOFTWARE\WOW6432Node\Policies\Microsoft\Windows\PowerShell\ModuleLogging\ModuleNames'
    if (-not (Test-Path $basePath)) {
        $null = New-Item $basePath -Force
    }
    Set-ItemProperty $basePath -Name "*" -Value "*"
}

function Enable-AuditPolicies {
    auditpol.exe /set /category:"Account Management" /subcategory:"Other Account Management Events" /success:enable /failure:enable
    auditpol.exe /set /category:"Account Management" /subcategory:"Security Group Management" /success:enable /failure:enable
    auditpol.exe /set /category:"Account Management" /subcategory:"User Account Management" /success:enable /failure:enable
    auditpol.exe /set /category:"Detailed Tracking" /subcategory:"Plug and Play Events" /success:enable /failure:disable
    auditpol.exe /set /category:"Detailed Tracking" /subcategory:"Process Creation" /success:enable /failure:enable
    auditpol.exe /set /category:"Logon/Logoff" /subcategory:"Account Lockout" /success:enable /failure:enable
    auditpol.exe /set /category:"Logon/Logoff" /subcategory:"Logoff" /success:enable /failure:disable
    auditpol.exe /set /category:"Logon/Logoff" /subcategory:"Logon" /success:enable /failure:enable
    auditpol.exe /set /category:"Logon/Logoff" /subcategory:"Other Logon/Logoff Events" /success:enable /failure:enable
    auditpol.exe /set /category:"Logon/Logoff" /subcategory:"Special Logon" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"Certification Services" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"Detailed File Share" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"File Share" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"File System" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"Filtering Platform Connection" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"Registry" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"Removable Storage" /success:enable /failure:enable
    auditpol.exe /set /category:"Object Access" /subcategory:"SAM" /success:enable /failure:enable
    wevtutil sl Microsoft-Windows-WMI-Activity/Operational /e:true
    wevtutil sl Microsoft-Windows-TaskScheduler/Operational /e:true
    wevtutil sl Microsoft-Windows-TerminalServices-RDPClient/Operational /e:true
    wevtutil sl Microsoft-Windows-TerminalServices-LocalSessionManager/Admin /e:true
    wevtutil sl Microsoft-Windows-TerminalServices-LocalSessionManager/Operational /e:true
    wevtutil sl Microsoft-Windows-GroupPolicy/Operational /e:true
    wevtutil sl Microsoft-Windows-DriverFrameworks-UserMode/Operational /e:true
    wevtutil sl Microsoft-Windows-Diagnosis-Scripted/Admin /e:true
    wevtutil sl Microsoft-Windows-Security-Mitigations/KernelMode /e:true
    gpupdate /force
}

if ($all) {
    Enable-PSScriptBlockLogging | Out-Null
    Enable-PSModuleLogging | Out-Null
    Enable-AllModuleLogging | Out-Null
    Enable-AuditPolicies | Out-Null
} else {
    if ($b) {
        Enable-PSScriptBlockLogging | Out-Null
    }
    if ($p) {
        Enable-PSModuleLogging | Out-Null
    }
    if ($m) {
        Enable-AllModuleLogging | Out-Null
    }
    if ($a) {
        Enable-AuditPolicies | Out-Null
    }
    # If no flags were provided, prompt the user.
    if (!$all -and !$b -and !$p -and !$m -and !$a) {
        Write-Output "Please input y/n for the following choices..."
        $confirmation_a = Read-Host "Do you want to configure PowerShell Script Block and Module Logging? (Default=n)"
        if ($confirmation_a -eq 'y') {
            Write-Output "Enabling PowerShell Script Block Logging..."
            Enable-PSScriptBlockLogging
            Write-Output "Done!"
            Write-Output "Enabling PowerShell Module Logging..."
            Enable-PSModuleLogging
            Write-Output "Done!"
            Write-Output "Enabling All PowerShell Module Logging..."
            Enable-AllModuleLogging
            Write-Output "Done!"
        }
        $confirmation_b = Read-Host "Do you want to enable the recommended audit policies? (Default=n)"
        if ($confirmation_b -eq 'y') {
            Write-Output "Applying recommended audit policies..."
            Enable-AuditPolicies
        }
        Write-Output "Script finished."
    }
}