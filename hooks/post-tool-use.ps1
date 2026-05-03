#!/usr/bin/env powershell
<#
.SYNOPSIS
    Post-tool-use hook: log file writes and run syntax checks.

.DESCRIPTION
    Runs after Write and Edit tool calls.
    - Logs the modified file to .claude/hook-log.jsonl
    - For Python projects: syntax check with py_compile
    - For Node projects: lint check if lint:file script exists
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
    exit 0
}

# Get file path from environment
$filePath = $env:CLAUDE_TOOL_FILE
if (-not $filePath) {
    exit 0
}

$projectRoot = Get-ProjectRoot
$projectLang = Get-ProjectLang

# Log the file write
try {
    Write-HookLog -EventType "post-tool-use" -Data @{
        tool = $env:CLAUDE_TOOL_TYPE
        file = $filePath
    }
} catch {
    Write-Warning "Failed to log file write: $_"
}

# Python: syntax check
if ($projectLang -eq "python" -and $filePath -match "\.py$") {
    try {
        $output = python -m py_compile $filePath 2>&1
        if ($LASTEXITCODE -ne 0) {
            Write-Host ""
            Write-Host "⚠ Python syntax error in $filePath" -ForegroundColor Yellow
            Write-Host $output
            Write-Host ""
            exit 1
        }
    } catch {
        # python or py_compile not available, skip
    }
}

# Node: lint check (if lint:file script exists)
if ($projectLang -eq "node" -and $filePath -match "\.(?:js|ts|jsx|tsx)$") {
    try {
        $hasLintScript = npm run --list 2>/dev/null | Select-String "lint:file" | Measure-Object | Select-Object -ExpandProperty Count
        if ($hasLintScript -gt 0) {
            $output = npm run lint:file -- $filePath 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Host ""
                Write-Host "⚠ Lint issues in $filePath" -ForegroundColor Yellow
                Write-Host $output
                Write-Host ""
            }
        }
    } catch {
        # npm not available, skip
    }
}

exit 0
