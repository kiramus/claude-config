#!/usr/bin/env powershell
<#
.SYNOPSIS
    Pre-tool-use hook: log commands and check for dangerous patterns.

.DESCRIPTION
    Runs before Bash and PowerShell tool calls.
    - Logs the command to .claude/hook-log.jsonl
    - Checks for dangerous command patterns and aborts if found
#>

param()

$ErrorActionPreference = "Continue"

# Import common functions
$scriptDir = Split-Path -Parent (Resolve-Path $PSCommandPath)
$libPath = Join-Path $scriptDir "lib" "common.ps1"
if (Test-Path $libPath) {
    . $libPath
} else {
    Write-Warning "Could not load common.ps1 from $libPath"
    exit 0  # Non-fatal, continue
}

# Get the command from environment variable or stdin
$command = $env:CLAUDE_TOOL_COMMAND
if (-not $command) {
    $command = $input | Out-String
}

if (-not $command) {
    exit 0
}

# Log the command
try {
    Write-HookLog -EventType "pre-tool-use" -Data @{
        tool = $env:CLAUDE_TOOL_TYPE
        command = $command.Trim()
    }
} catch {
    Write-Warning "Failed to log command: $_"
}

# Check for dangerous patterns
if (Test-DangerousCommand -Command $command) {
    Write-Host ""
    Write-Host "⛔ DANGEROUS COMMAND BLOCKED: $command" -ForegroundColor Red
    Write-Host "This command matches a dangerous pattern and has been blocked." -ForegroundColor Red
    Write-Host ""
    exit 1  # Abort the tool call
}

exit 0
