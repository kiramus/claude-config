#!/usr/bin/env powershell
<#
.SYNOPSIS
    Notification hook: send Windows notifications when Claude needs input.

.DESCRIPTION
    Runs on notification events.
    - Sends a Windows system notification
    - Falls back gracefully if notifications aren't available
    - Logs the notification event
#>

param()

$ErrorActionPreference = "Continue"

# Import common functions
$scriptDir = Split-Path -Parent (Resolve-Path $PSCommandPath)
$libPath = Join-Path $scriptDir "lib" "common.ps1"
if (Test-Path $libPath) {
    . $libPath
} else {
    exit 0
}

$title = $env:CLAUDE_NOTIFICATION_TITLE
$message = $env:CLAUDE_NOTIFICATION_MESSAGE

if (-not $title -or -not $message) {
    exit 0
}

# Log the notification
try {
    Write-HookLog -EventType "notification" -Data @{
        title = $title
        message = $message
    }
} catch {
    Write-Warning "Failed to log notification: $_"
}

# Try to send a Windows notification
$notificationSent = $false

# Method 1: Use Windows Forms MessageBox (more reliable)
try {
    Add-Type -AssemblyName System.Windows.Forms
    $result = [System.Windows.Forms.MessageBox]::Show(
        $message,
        $title,
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Information
    )
    $notificationSent = $true
} catch {
    # Windows Forms not available, try method 2
}

# Method 2: Use Windows msg command (requires admin, but works in terminal)
if (-not $notificationSent) {
    try {
        $fullMessage = "$title`n$message"
        msg * $fullMessage /TIME:10 2>/dev/null
        $notificationSent = $true
    } catch {
        # msg command failed, skip
    }
}

# If neither method worked, the notification is silently skipped
# (This is expected in some environments like CI or non-interactive sessions)

exit 0
