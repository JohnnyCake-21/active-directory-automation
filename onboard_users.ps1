# ============================================================
# onboard_users.ps1
# Author: Johnthan Torres
# Description: Bulk onboards new users into Active Directory
#              from a CSV file. Logs all actions with timestamps.
# ============================================================

# --- Configuration ---
$CSVPath = ".\users.csv"
$LogPath = ".\logs\onboard_log.txt"
$DefaultOU = "OU=Employees,DC=company,DC=local"

# --- Create logs folder if it doesn't exist ---
if (-not (Test-Path ".\logs")) {
    New-Item -ItemType Directory -Path ".\logs" | Out-Null
}

# --- Start Log ---
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $LogPath -Value "===== Onboarding Run: $timestamp ====="

# --- Import CSV ---
$users = Import-Csv -Path $CSVPath

foreach ($user in $users) {

    $fullName = "$($user.FirstName) $($user.LastName)"
    $securePassword = ConvertTo-SecureString $user.Password -AsPlainText -Force

    try {
        New-ADUser `
            -GivenName $user.FirstName `
            -Surname $user.LastName `
            -Name $fullName `
            -SamAccountName $user.Username `
            -UserPrincipalName "$($user.Username)@company.local" `
            -Department $user.Department `
            -Title $user.Title `
            -Manager $user.Manager `
            -Path $DefaultOU `
            -AccountPassword $securePassword `
            -Enabled $true

        $log = "[SUCCESS] $timestamp | Created user: $($user.Username) | Dept: $($user.Department)"
        Write-Host $log -ForegroundColor Green
        Add-Content -Path $LogPath -Value $log

    } catch {
        $log = "[ERROR] $timestamp | Failed to create: $($user.Username) | $_"
        Write-Host $log -ForegroundColor Red
        Add-Content -Path $LogPath -Value $log
    }
}

Add-Content -Path $LogPath -Value "===== Onboarding Complete ====="
Write-Host "`nOnboarding complete. Log saved to $LogPath"