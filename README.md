# Active Directory Automation

**Author:** Johnthan Torres  
**Skills Demonstrated:** PowerShell, Active Directory, SysAdmin Automation, Logging, CSV Processing

---

## Overview

This project automates the onboarding and offboarding of employees in a Windows Active Directory environment using PowerShell. It is designed to replace manual, error-prone user management tasks with a repeatable, logged, and auditable process.

This mirrors real SysAdmin workflows used in enterprise IT departments daily.

---

## Scripts

### `onboard_users.ps1`
Reads a CSV file of new hires and automatically:
- Creates Active Directory user accounts
- Sets passwords, departments, titles, and managers
- Places users in the correct Organizational Unit (OU)
- Logs every action with a timestamp to `/logs/onboard_log.txt`

### `offboard_users.ps1`
Reads the same CSV and automatically:
- Disables the user account
- Removes the user from all security groups (except Domain Users)
- Moves the account to a Disabled OU for audit retention
- Logs every action with a timestamp to `/logs/offboard_log.txt`

---

## File Structure
    active-directory-automation/
        ├── onboard_users.ps1
        ├── offboard_users.ps1
        ├── users.csv
        ├── logs/
        │   ├── onboard_log.txt
        │   └── offboard_log.txt
        └── README.md
---

## How to Use

### Prerequisites
- Windows Server environment with Active Directory Domain Services (AD DS)
- PowerShell 5.1 or later
- RSAT (Remote Server Administration Tools) installed
- Domain Admin or delegated OU permissions

### Steps

1. Clone or download this repository
2. Edit `users.csv` with your actual user data
3. Update the `$DefaultOU` and `$DisabledOU` variables in each script to match your domain structure
4. Run in PowerShell as Administrator:

**Onboard:**
```powershell
.\onboard_users.ps1
```

**Offboard:**
```powershell
.\offboard_users.ps1
```

---

## Sample Log Output

===== Onboarding Run: 2026-04-19 14:32:01 =====

[SUCCESS] 2026-04-19 14:32:01 | Created user: jsmith | Dept: IT
[SUCCESS] 2026-04-19 14:32:02 | Created user: slee | Dept: HR
[ERROR]   2026-04-19 14:32:03 | Failed to create: crivera | User already exists

===== Onboarding Complete =====

---

## Notes

> This project was built and tested in a simulated environment.
> Scripts are written to production standards and designed for deployment
> in a live Windows Server / Active Directory environment.

---

## Real World Application (Self reminder)

In enterprise environments, IT teams onboard and offboard dozens of users
per month. Manual account creation is slow and error prone. This automation
reduces that process from 30+ minutes of manual work to a single script
execution — with a full audit log for compliance.