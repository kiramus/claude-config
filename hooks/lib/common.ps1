<#
.SYNOPSIS
    Shared PowerShell utilities for claude-config hooks
#>

param()

$ErrorActionPreference = "SilentlyContinue"

# Ensure we have a project root
function Get-ProjectRoot {
    $current = Get-Location
    while ($current.Path -ne $current.Drive.Name) {
        if (Test-Path (Join-Path $current.Path ".git")) {
            return $current.Path
        }
        $current = Split-Path $current.Path
    }
    return Get-Location
}

# Initialize and append to hook log
function Write-HookLog {
    param(
        [Parameter(Mandatory = $true)]
        [string]$EventType,

        [hashtable]$Data = @{}
    )

    $projectRoot = Get-ProjectRoot
    $logDir = Join-Path $projectRoot ".claude"
    $logFile = Join-Path $logDir "hook-log.jsonl"

    # Ensure .claude directory exists
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }

    $entry = @{
        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fffZ")
        event = $EventType
        data = $Data
    }

    $json = $entry | ConvertTo-Json -Compress
    Add-Content -Path $logFile -Value $json -Encoding UTF8 -Force
}

# Get project language (read from env or auto-detect)
function Get-ProjectLang {
    $env:CLAUDE_PROJECT_LANG | Select-Object { if ([string]::IsNullOrWhiteSpace($_)) { $null } else { $_ } }

    if ($null -eq $env:CLAUDE_PROJECT_LANG -or [string]::IsNullOrWhiteSpace($env:CLAUDE_PROJECT_LANG)) {
        $projectRoot = Get-ProjectRoot

        # Auto-detect
        if (Test-Path (Join-Path $projectRoot "package.json")) { return "node" }
        if (Test-Path (Join-Path $projectRoot "pyproject.toml")) { return "python" }
        if (Test-Path (Join-Path $projectRoot "poetry.lock")) { return "python" }
        if (Test-Path (Join-Path $projectRoot "requirements.txt")) { return "python" }
        if (Test-Path (Join-Path $projectRoot "Cargo.toml")) { return "rust" }
        if (Test-Path (Join-Path $projectRoot "go.mod")) { return "go" }

        return $null
    }

    return $env:CLAUDE_PROJECT_LANG
}

# Test for dangerous command patterns
function Test-DangerousCommand {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Command
    )

    # Patterns that should never be allowed
    $dangerousPatterns = @(
        'rm\s+-rf\s+/',        # rm -rf /
        '\|\s*(?:bash|sh|cmd|powershell|pwsh)',  # pipe to shell
        'DROP\s+TABLE',        # SQL injection
        'DELETE\s+FROM.*WHERE\s+1',  # Delete all
        'git\s+push\s+--force', # Force push
        'Set-MpPreference.*DisableRealtimeMonitoring\s+\$true',  # Disable Windows Defender
        'git\s+reset\s+--hard'  # Reset hard
    )

    foreach ($pattern in $dangerousPatterns) {
        if ($Command -match $pattern) {
            return $true  # Dangerous
        }
    }

    return $false
}

# Get current session file path
function Get-SessionFile {
    $projectRoot = Get-ProjectRoot
    $sessionsDir = Join-Path $projectRoot ".claude" "sessions"

    # Ensure sessions directory exists
    if (-not (Test-Path $sessionsDir)) {
        New-Item -ItemType Directory -Path $sessionsDir -Force | Out-Null
    }

    $timestamp = Get-Date -Format "yyyy-MM-dd-HH-mm"
    $sessionFile = Join-Path $sessionsDir "$timestamp.md"

    return $sessionFile
}

# Export functions
Export-ModuleMember -Function @(
    'Get-ProjectRoot',
    'Write-HookLog',
    'Get-ProjectLang',
    'Test-DangerousCommand',
    'Get-SessionFile'
)
