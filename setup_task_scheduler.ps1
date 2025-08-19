# PowerShell script to set up Windows Task Scheduler for Notion Article Summarizer
# Run this script as Administrator

param(
    [string]$ScriptPath = "C:\Users\mano.kalathil\notion-summarizer\notion_summarizer.py",
    [string]$WorkingDir = "C:\Users\mano.kalathil\notion-summarizer",
    [string]$TaskName = "Notion Article Summarizer"
)

Write-Host "Setting up Windows Task Scheduler for Notion Article Summarizer..." -ForegroundColor Green

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Host "This script must be run as Administrator!" -ForegroundColor Red
    Write-Host "Please right-click PowerShell and select 'Run as Administrator'" -ForegroundColor Yellow
    exit 1
}

# Check if Python is available
try {
    $pythonVersion = python --version 2>&1
    Write-Host "Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "Python not found in PATH!" -ForegroundColor Red
    Write-Host "Please ensure Python is installed and added to PATH" -ForegroundColor Yellow
    exit 1
}

# Check if script exists
if (-not (Test-Path $ScriptPath)) {
    Write-Host "Script not found at: $ScriptPath" -ForegroundColor Red
    exit 1
}

# Create the task action using virtual environment
$venvPython = Join-Path $WorkingDir ".venv\Scripts\python.exe"
$action = New-ScheduledTaskAction -Execute $venvPython -Argument $ScriptPath -WorkingDirectory $WorkingDir

# Create the trigger (every 4 hours)
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Hours 4) -RepetitionDuration (New-TimeSpan -Days 365)

# Create task settings
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RunOnlyIfNetworkAvailable

# Create the task
try {
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Description "Runs Notion Article Summarizer every 4 hours" -Force
    Write-Host "Task '$TaskName' created successfully!" -ForegroundColor Green
    Write-Host "The task will run every 4 hours starting from now" -ForegroundColor Green
    
    # Show task info
    Write-Host "`nTask Details:" -ForegroundColor Cyan
    Get-ScheduledTask -TaskName $TaskName | Format-List Name, State, LastRunTime, NextRunTime
    
} catch {
    Write-Host "Error creating task: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nSetup complete! The summarizer will now run automatically every 4 hours." -ForegroundColor Green
Write-Host "You can manage this task in Task Scheduler (taskschd.msc)" -ForegroundColor Yellow
