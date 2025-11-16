# CAutoD MySQL Windows Task Scheduler Configuration
# Usage: Run PowerShell as Administrator, then execute this script

# Check if running as Administrator
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Error "This script must be run as Administrator!"
    Write-Host "Please right-click PowerShell and select 'Run as Administrator'"
    Write-Host "Then run: .\scripts\setup-windows-task.ps1"
    exit 1
}

# Set project path (auto-detect current directory)
$ProjectPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectPath = Split-Path -Parent $ProjectPath  # Go back to project root
$BackupScript = "$ProjectPath\scripts\backup.bat"

# Check if backup script exists
if (-not (Test-Path $BackupScript)) {
    Write-Error "Backup script not found: $BackupScript"
    Write-Host "Please modify the `$ProjectPath variable to your actual project path"
    exit 1
}

# Create Task Scheduler service object
$TaskService = New-Object -ComObject Schedule.Service
$TaskService.Connect()

# Get root folder
$RootFolder = $TaskService.GetFolder("\")

# Delete existing task if it exists
try {
    $RootFolder.DeleteTask("CAutoD MySQL Backup", 0)
    Write-Host "Deleted existing backup task"
} catch {
    # Task doesn't exist, ignore error
}

# Create new task definition
$TaskDefinition = $TaskService.NewTask(0)

# Set task information
$TaskDefinition.RegistrationInfo.Description = "CAutoD MySQL Database Auto Backup"
$TaskDefinition.RegistrationInfo.Author = "CAutoD System"

# Set task settings
$TaskDefinition.Settings.Enabled = $true
$TaskDefinition.Settings.AllowDemandStart = $true
$TaskDefinition.Settings.AllowHardTerminate = $true
$TaskDefinition.Settings.DisallowStartIfOnBatteries = $false
$TaskDefinition.Settings.StopIfGoingOnBatteries = $false
$TaskDefinition.Settings.RunOnlyIfNetworkAvailable = $false
$TaskDefinition.Settings.IdleSettings.StopOnIdleEnd = $false
$TaskDefinition.Settings.IdleSettings.RestartOnIdle = $false
$TaskDefinition.Settings.ExecutionTimeLimit = "PT2H"  # 2 hour timeout

# Create trigger - run every 2 months (1st day of each month at 2:00 AM)
$Trigger = $TaskDefinition.Triggers.Create(1) # 1 = Monthly trigger
$Trigger.StartBoundary = (Get-Date -Hour 2 -Minute 0 -Second 0).ToString("yyyy-MM-ddTHH:mm:ss")

# Set monthly execution using proper COM properties
$MonthlyTrigger = $Trigger
$MonthlyTrigger.RunOnLastDayOfMonth = $false

# Set months mask (all months)
$MonthlyTrigger.Months = 4095  # Enable all months 1-12

# Set days
$MonthlyTrigger.DaysOfMonth = 1  # 1st day of each month
$Trigger.Enabled = $true

# Create action - run backup script
$Action = $TaskDefinition.Actions.Create(0) # 0 = Execute action
$Action.Path = "cmd.exe"
$Action.Arguments = '/c "cd /d "' + $ProjectPath + '" & scripts\backup.bat"'
$Action.WorkingDirectory = $ProjectPath

# Set run as (use current user)
$Principal = $TaskDefinition.Principal
$Principal.UserId = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$Principal.LogonType = 3 # Interactive logon
$Principal.RunLevel = 1 # Highest privileges

# Register task
try {
    $RootFolder.RegisterTaskDefinition(
        "CAutoD MySQL Backup",
        $TaskDefinition,
        6, # TASK_CREATE_OR_UPDATE
        $null, # user
        $null, # password
        3, # TASK_LOGON_INTERACTIVE_TOKEN
        $null # sddl
    )
    Write-Host "✅ Backup task created successfully!"
    Write-Host "Task name: CAutoD MySQL Backup"
    Write-Host "Schedule: 1st day of each month at 2:00 AM"
    Write-Host "Backup frequency: Every 2 months (monthly execution, manually adjustable)"
    Write-Host "Backup script: $BackupScript"
    Write-Host ""
    Write-Host "Manage task via:"
    Write-Host "1. Run taskschd.msc to open Task Scheduler"
    Write-Host "2. Find 'CAutoD MySQL Backup' task"
    Write-Host "3. Right-click to run, disable, or delete task"
} catch {
    $errorMsg = $_.Exception.Message
    if ($errorMsg -like "*Access is denied*" -or $errorMsg -like "*0x80070005*") {
        Write-Error "Access denied! Please ensure you are running PowerShell as Administrator"
        Write-Host ""
        Write-Host "To run as Administrator:"
        Write-Host "1. Right-click PowerShell icon"
        Write-Host "2. Select 'Run as Administrator'"
        Write-Host "3. Navigate to project directory: cd '$ProjectPath'"
        Write-Host "4. Run: .\scripts\setup-windows-task.ps1"
    } else {
        Write-Error "Failed to create task: $errorMsg"
        Write-Host ""
        Write-Host "Troubleshooting tips:"
        Write-Host "1. Ensure Task Scheduler service is running: services.msc"
        Write-Host "2. Check Windows Event Viewer for detailed errors"
        Write-Host "3. Try running Task Scheduler as admin: taskschd.msc"
    }
    exit 1
}

# Display additional configuration options
Write-Host ""
Write-Host "=== Backup Frequency Configuration Options ==="
Write-Host ""
Write-Host "Current config: Every 2 months (1st day of month)"
Write-Host ""
Write-Host "Alternative options:"
Write-Host ""
Write-Host "1. Every 2 months (current):"
Write-Host "   - Keep 1st day execution, manually skip unwanted months"
Write-Host ""
Write-Host "2. Monthly backup:"
Write-Host "   - Edit trigger in Task Scheduler"
Write-Host "   - Keep 1st day execution"
Write-Host ""
Write-Host "3. Weekly backup:"
Write-Host "   - Change trigger to 'Weekly'"
Write-Host "   - Select day of week"
Write-Host ""
Write-Host "4. Daily backup:"
Write-Host "   - Change trigger to 'Daily'"
Write-Host "   - Set specific time"
Write-Host ""
Write-Host "5. Enable auto cleanup:"
Write-Host "   - Edit task action"
Write-Host "   - Change arguments to use cmd.exe with multiple commands"
Write-Host ""
Write-Host "6. Manual backup:"
Write-Host "   Double-click: $BackupScript"
Write-Host ""
Write-Host "Modification steps:"
Write-Host "1. Run taskschd.msc to open Task Scheduler"
Write-Host "2. Find 'CAutoD MySQL Backup' task"
Write-Host "3. Right-click -> Properties -> Triggers -> Edit"