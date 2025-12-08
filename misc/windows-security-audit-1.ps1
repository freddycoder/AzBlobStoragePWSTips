# A basic PowerShell script that execute a basic security audit on a Windows machine

param(

)

# Check if the script is running with administrative privileges
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script must be run as an administrator." -ForegroundColor Red
    exit
}

# Function to check for Windows Updates
function Get-WindowsUpdatesStatus {
    Write-Host "Checking for Windows Updates..."
    $updates = New-Object -ComObject Microsoft.Update.Session
    $searcher = $updates.CreateUpdateSearcher()
    $result = $searcher.Search("IsInstalled=0 and Type='Software'")
    if ($result.Updates.Count -eq 0) {
        Write-Host "No pending Windows Updates found." -ForegroundColor Green
    } else {
        Write-Host "Pending Windows Updates:" -ForegroundColor Yellow
        foreach ($update in $result.Updates) {
            Write-Host "- " $update.Title
        }
    }

    return $result.Updates
}

# Function to check for enabled Windows Firewall
function Get-WindowsFirewallStatus {
    Write-Host "Checking Windows Firewall status..."
    $firewall = Get-NetFirewallProfile
    foreach ($fwProfile in $firewall) {
        if ($fwProfile.Enabled) {
            Write-Host "$($fwProfile.Name) Firewall is ENABLED." -ForegroundColor Green
        } else {
            Write-Host "$($fwProfile.Name) Firewall is DISABLED." -ForegroundColor Red
        }
    }
    return $firewall
}

# Function to check for antivirus status
function Get-AntivirusStatus {
    Write-Host "Checking Antivirus status..."
    $antivirus = Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntivirusProduct
    if ($antivirus) {
        foreach ($av in $antivirus) {
            Write-Host "Antivirus Product: $($av.displayName) - State: $($av.productState)" -ForegroundColor Green
        }
    } else {
        Write-Host "No Antivirus product found!" -ForegroundColor Red
    }
    return $antivirus
}

# Function to check for enabled User Account Control (UAC)
function Get-UACStatus {
    Write-Host "Checking User Account Control (UAC) status..."
    $uac = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA"
    if ($uac.EnableLUA -eq 1) {
        Write-Host "User Account Control (UAC) is ENABLED." -ForegroundColor Green
    } else {
        Write-Host "User Account Control (UAC) is DISABLED." -ForegroundColor Red
    }
    return $uac
}

# Function to check for bitlocker status
function Get-BitLockerStatus {
    Write-Host "Checking BitLocker status..."
    $bitlocker = Get-BitLockerVolume
    foreach ($volume in $bitlocker) {
        if ($volume.VolumeStatus -eq 'FullyEncrypted') {
            Write-Host "Drive $($volume.MountPoint) is FULLY ENCRYPTED." -ForegroundColor Green
        } else {
            Write-Host "Drive $($volume.MountPoint) is NOT ENCRYPTED." -ForegroundColor Red
        }
    }
    return $bitlocker
}

# Execute the security checks
$updateStatus = Get-WindowsUpdatesStatus
$firewallStatus = Get-WindowsFirewallStatus
$antivirusStatus = Get-AntivirusStatus
$uacStatus = Get-UACStatus   
$bitlockerStatus = Get-BitLockerStatus

Write-Host "Windows Security Audit Completed." -ForegroundColor Cyan

$auditResults = @{
    WindowsUpdatesPending = $updateStatus
    FirewallEnabled = $firewallStatus
    AntivirusInstalled = $antivirusStatus
    UACEnabled = $uacStatus
    BitLockerStatus = $bitlockerStatus
}

ConvertTo-Json $auditResults | Out-File -FilePath ".\audit_results.json" -Encoding UTF8