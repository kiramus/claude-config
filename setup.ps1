#!/usr/bin/env powershell
<#
.SYNOPSIS
    Integrate claude-config into a project. Run from the project root.

.DESCRIPTION
    Sets up Claude Code configuration from the claude-config submodule.
    Creates .claude/ directory, copies settings and commands, and updates .gitignore.

.EXAMPLE
    powershell -File .claude-config/setup.ps1
#>

param()

$ErrorActionPreference = "Stop"

function Write-Status($message) {
    Write-Host "▶ $message" -ForegroundColor Cyan
}

function Write-Success($message) {
    Write-Host "✓ $message" -ForegroundColor Green
}

function Write-Warning($message) {
    Write-Host "⚠ $message" -ForegroundColor Yellow
}

function Write-Error-Custom($message) {
    Write-Host "✗ $message" -ForegroundColor Red
}

$projectRoot = Get-Location
$submodulePath = Join-Path $projectRoot ".claude-config"
$claudeDir = Join-Path $projectRoot ".claude"
$commandsDir = Join-Path $claudeDir "commands"

# Verify preconditions
Write-Status "Verifying prerequisites..."

if (-not (Test-Path (Join-Path $projectRoot ".git"))) {
    Write-Error-Custom "Not a git repository. Run this from your project root."
    exit 1
}

if (-not (Test-Path $submodulePath)) {
    Write-Error-Custom "Submodule not found at .claude-config/"
    Write-Host "Add it first: git submodule add git@github.com:kiramus/claude-config.git .claude-config"
    exit 1
}

$setupScript = Join-Path $submodulePath "setup.ps1"
$scriptDir = Split-Path -Parent (Resolve-Path $setupScript)
if ((Resolve-Path $projectRoot) -eq (Resolve-Path $scriptDir)) {
    Write-Error-Custom "Do not run this script from inside the submodule directory."
    exit 1
}

Write-Success "Prerequisites verified"

# Create directories
Write-Status "Creating directories..."
if (-not (Test-Path $claudeDir)) {
    New-Item -ItemType Directory -Path $claudeDir | Out-Null
    Write-Success "Created .claude/"
} else {
    Write-Warning ".claude/ already exists"
}

if (-not (Test-Path $commandsDir)) {
    New-Item -ItemType Directory -Path $commandsDir | Out-Null
    Write-Success "Created .claude/commands/"
} else {
    Write-Warning ".claude/commands/ already exists"
}

# Copy settings.json
Write-Status "Copying settings..."
$sourceSettings = Join-Path $submodulePath "settings.json"
$targetSettings = Join-Path $claudeDir "settings.json"

if (Test-Path $targetSettings) {
    $response = Read-Host ".claude/settings.json already exists. Overwrite? (y/n)"
    if ($response -eq "y") {
        Copy-Item $sourceSettings $targetSettings -Force
        Write-Success "Updated .claude/settings.json"
    } else {
        Write-Warning "Skipped .claude/settings.json"
    }
} else {
    Copy-Item $sourceSettings $targetSettings
    Write-Success "Copied .claude/settings.json"
}

# Copy statusline script
Write-Status "Copying statusline script..."
$sourceStatusline = Join-Path $submodulePath "statusline.ps1"
$targetStatusline = Join-Path $claudeDir "statusline.ps1"

if (Test-Path $sourceStatusline) {
    Copy-Item $sourceStatusline $targetStatusline -Force
    Write-Success "Copied statusline.ps1"
} else {
    Write-Warning "statusline.ps1 not found in submodule"
}

# Copy .mcp.json
Write-Status "Copying MCP configuration..."
$sourceMcpJson = Join-Path $submodulePath ".mcp.json"
$targetMcpJson = Join-Path $projectRoot ".mcp.json"

if (Test-Path $sourceMcpJson) {
    if (Test-Path $targetMcpJson) {
        $response = Read-Host ".mcp.json already exists. Overwrite? (y/n)"
        if ($response -eq "y") {
            Copy-Item $sourceMcpJson $targetMcpJson -Force
            Write-Success "Updated .mcp.json"
        } else {
            Write-Warning "Skipped .mcp.json"
        }
    } else {
        Copy-Item $sourceMcpJson $targetMcpJson
        Write-Success "Copied .mcp.json"
    }
} else {
    Write-Warning ".mcp.json not found in submodule"
}

# Copy commands
Write-Status "Copying commands..."
$sourceCommands = Join-Path $submodulePath "commands"
$commandsCopied = 0

if (Test-Path $sourceCommands) {
    Get-ChildItem $sourceCommands -Filter "*.md" | ForEach-Object {
        $sourceCmd = $_.FullName
        $targetCmd = Join-Path $commandsDir $_.Name

        if (Test-Path $targetCmd) {
            $response = Read-Host "$($_.Name) already exists. Overwrite? (y/n)"
            if ($response -eq "y") {
                Copy-Item $sourceCmd $targetCmd -Force
                $commandsCopied++
            }
        } else {
            Copy-Item $sourceCmd $targetCmd
            $commandsCopied++
        }
    }
    Write-Success "Copied $commandsCopied command(s)"
} else {
    Write-Warning "No commands found in submodule"
}

# Copy CLAUDE.md template
Write-Status "Copying project template..."
$sourceTemplate = Join-Path $submodulePath "CLAUDE.md.template"
$targetTemplate = Join-Path $projectRoot "CLAUDE.md"

if (Test-Path $targetTemplate) {
    Write-Warning "CLAUDE.md already exists. Skipped (edit it manually if needed)"
} else {
    if (Test-Path $sourceTemplate) {
        Copy-Item $sourceTemplate $targetTemplate
        Write-Success "Created CLAUDE.md — edit it with your project details"
    } else {
        Write-Error-Custom "CLAUDE.md.template not found in submodule"
    }
}

# Update .gitignore
Write-Status "Updating .gitignore..."
$gitignorePath = Join-Path $projectRoot ".gitignore"
$entriesToAdd = @(
    ".claude/settings.local.json",
    ".claude/hook-log.jsonl",
    ".claude/sessions/"
)

$needsUpdate = $false
$existing = @()

if (Test-Path $gitignorePath) {
    $existing = Get-Content $gitignorePath | Where-Object { $_.Trim() -and -not $_.StartsWith("#") }
}

$toAdd = @()
foreach ($entry in $entriesToAdd) {
    if ($entry -notin $existing) {
        $toAdd += $entry
        $needsUpdate = $true
    }
}

if ($needsUpdate) {
    Add-Content $gitignorePath ""
    Add-Content $gitignorePath "# Claude Code configuration (added by setup.ps1)"
    $toAdd | ForEach-Object { Add-Content $gitignorePath $_ }
    Write-Success "Updated .gitignore"
} else {
    Write-Warning ".gitignore already contains necessary entries"
}

# Summary
Write-Host ""
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Edit CLAUDE.md with your project details"
Write-Host "  2. Review and customize .claude/settings.json"
Write-Host "  3. Commit: git add .gitmodules .claude-config/ .claude/ CLAUDE.md"
Write-Host "  4. Commit: git commit -m 'Setup: integrate claude-config'"
Write-Host ""
