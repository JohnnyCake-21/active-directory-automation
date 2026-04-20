# ============================================================
# offboard_users.ps1
# Author: Johnthan Torres
# Description: Bulk offboards users from Active Directory.
#              Disables accounts, clears group memberships,
#              moves user to a Disabled OU, and logs all actions.
# ============================================================

# --- Configuration ---
$CSVPath = ".\users.csv"
$LogPath = ".\logs\offboard_log.txt"
$DisabledOU = "OU=Disabled,DC=company,DC=local"

# --- Create logs folder if it doesn't exist ---
if (-not (Test-Path ".\logs")) {
    New-Item -ItemType Directory -Path ".\logs" | Out-Null
}

# --- Start Log ---
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path $LogPath -Value "===== Offboarding Run: $timestamp ====="

# --- Import CSV ---
$users = Import-Csv -Path $CSVPath

foreach ($user in $users) {

    $username = $user.Username

    try {
        # Disable the account
        Disable-ADAccount -Identity $username

        # Remove from all groups except Domain Users
        $groups = Get-ADPrincipalGroupMembership -Identity $username |
                  Where-Object { $_.Name -ne "Domain Users" }

        foreach ($group in $groups) {
            Remove-ADGroupMember -Identity $group -Members $username -Confirm:$false
        }

        # Move to Disabled OU
        $userDN = (Get-ADUser -Identity $username).DistinguishedName
        Move-ADObject -Identity $userDN -TargetPath $DisabledOU

        $log = "[SUCCESS] $timestamp | Offboarded: $username | Moved to Disabled OU"
        Write-Host $log -ForegroundColor Green
        Add-Content -Path $LogPath -Value $log

    } catch {
        $log = "[ERROR] $timestamp | Failed to offboard: $username | $_"
        Write-Host $log -ForegroundColor Red
        Add-Content -Path $LogPath -Value $log
    }
}

Add-Content -Path $LogPath -Value "===== Offboarding Complete ====="
Write-Host "`nOffboarding complete. Log saved to $LogPath"