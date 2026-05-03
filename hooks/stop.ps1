#!/usr/bin/env powershell
<#
.SYNOPSIS
    Stop hook: write session summary and check for uncommitted changes.

.DESCRIPTION
    Runs when Claude Code session ends (Stop event).
    - Creates a session summary file with timestamp
    - Records git status
    - Warns if there are staged-but-uncommitted changes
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

$projectRoot = Get-ProjectRoot

# Create session summary
try {
    $sessionFile = Get-SessionFile
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss UTC"

    # Get the last log entry
    $logFile = Join-Path $projectRoot ".claude" "hook-log.jsonl"
    $lastAction = "Session started"
    if (Test-Path $logFile) {
        $lastLine = Get-Content $logFile | Select-Object -Last 1
        if ($lastLine) {
            $lastEntry = $lastLine | ConvertFrom-Json -ErrorAction SilentlyContinue
            if ($lastEntry.event) {
                $lastAction = "Last action: $($lastEntry.event)"
            }
        }
    }

    # Get git status
    $gitStatus = $null
    try {
        $gitStatus = git status --short 2>/dev/null
    } catch {
        # Not a git repo or git not available
    }

    # Write session file
    $content = @(
        "# Claude Code Session"
        ""
        "**Timestamp:** $timestamp"
        "**Last action:** $lastAction"
        ""
        "## Git Status"
        ""
        "```"
    )

    if ($gitStatus) {
        $content += $gitStatus
    } else {
        $content += "(clean)"
    }

    $content += @(
        "```"
        ""
    )

    $content -join "`n" | Set-Content -Path $sessionFile -Encoding UTF8

    # Log the session end
    Write-HookLog -EventType "stop" -Data @{
        session_file = $sessionFile
    }

} catch {
    Write-Warning "Failed to create session summary: $_"
}

# Check for staged changes
try {
    $staged = git diff --cached --name-only 2>/dev/null
    if ($staged) {
        Write-Host ""
        Write-Host "⚠ Warning: There are staged changes not yet committed:" -ForegroundColor Yellow
        Write-Host ""
        $staged | ForEach-Object { Write-Host "  + $_" }
        Write-Host ""
        Write-Host "Run 'git commit' to commit them, or 'git restore --staged' to unstage." -ForegroundColor Yellow
        Write-Host ""
    }
} catch {
    # Not a git repo or git not available, skip
}

exit 0
