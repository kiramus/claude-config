#!/usr/bin/env powershell
<#
.SYNOPSIS
    Custom statusline for Claude Code showing model, branch, tokens, and status
#>

param()

$ErrorActionPreference = "SilentlyContinue"

$parts = @()

# 1. Model (from settings or env)
$model = $env:CLAUDE_MODEL
if (-not $model) {
    $model = "haiku"
}
$parts += "🤖 $model"

# 2. Git branch
try {
    $branch = git rev-parse --abbrev-ref HEAD 2>/dev/null
    if ($branch) {
        # Shorten branch name if too long
        if ($branch.Length -gt 15) {
            $branch = $branch.Substring(0, 12) + "..."
        }
        $parts += "🌿 $branch"
    }
} catch {
    # Not a git repo
}

# 3. Token usage (if available from context)
if ($env:CLAUDE_TOKEN_USAGE) {
    $tokens = $env:CLAUDE_TOKEN_USAGE
    $parts += "🔋 $tokens"
}

# 4. Status indicator
if ($env:CLAUDE_STATUS) {
    $status = $env:CLAUDE_STATUS
    if ($status -eq "thinking") {
        $parts += "💭 thinking"
    } elseif ($status -eq "working") {
        $parts += "⚙️ working"
    } elseif ($status -eq "done") {
        $parts += "✓ done"
    }
}

# Join and output
$output = $parts -join " │ "
Write-Host $output -NoNewline
