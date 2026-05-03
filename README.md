# claude-config — Shared Claude Code Configuration

A reusable repository of Claude Code configuration templates, hooks, and commands that can be integrated into projects via git submodule.

## What's Included

- **CLAUDE.md.template** — Project guidelines template for Claude
- **settings.json** — Baseline permissions, environment variables, and hook configuration
- **Custom slash commands** — `/commit`, `/review`, `/sprint`, `/explain`, `/cleanup`
- **Hooks** — Automated logging, syntax checking, session summaries, and safety guards

## Quick Start

### 1. Add as a submodule

From your project root:

```powershell
git submodule add git@github.com:kiramus/claude-config.git .claude-config
cd .claude-config
git checkout main
cd ..
```

### 2. Run the setup script

```powershell
powershell -File .claude-config/setup.ps1
```

This script:
- Creates `.claude/` and `.claude/commands/` directories
- Copies `settings.json` → `.claude/settings.json`
- Copies all commands → `.claude/commands/`
- Copies `CLAUDE.md.template` → `CLAUDE.md` (create only, does not overwrite)
- Updates `.gitignore` to include `.claude/settings.local.json`

### 3. Customize for your project

Edit the newly created files:

- **CLAUDE.md** — Fill in your project's tech stack, conventions, coding standards, and what Claude should never do
- **.claude/settings.json** — Customize permissions and environment variables for your project
- **.claude/commands/*.md** — Optionally extend or modify the slash commands
- **.claude/settings.local.json** (create if needed) — Local overrides that won't be committed

### 4. Commit

```powershell
git add .gitmodules .claude-config/ .claude/ CLAUDE.md
git commit -m "Setup: integrate claude-config"
```

## Updating the Configuration

### Hooks and utilities

Hooks are **not copied** — they live in the submodule and are referenced by path. When the submodule is updated, hook improvements take effect immediately:

```powershell
git submodule update --remote
```

### Commands and settings

Commands and `settings.json` are **copied** and expected to diverge per-project. To pull the latest versions:

```powershell
git submodule update --remote
powershell -File .claude-config/setup.ps1
```

Then review any changes (it will skip existing files by default).

## How It Works

### Directory Layout (Post-Setup)

```
your-project/
├── .claude-config/              ← submodule (read-only, versioned)
├── .claude/
│   ├── settings.json            ← copied, customizable per-project
│   ├── settings.local.json      ← optional, local overrides (gitignored)
│   └── commands/
│       ├── commit.md
│       ├── review.md
│       ├── sprint.md
│       ├── explain.md
│       └── cleanup.md
├── CLAUDE.md                    ← copied, filled in per-project
└── [your project files...]
```

### Hook Execution

Hooks are configured in `.claude/settings.json` and reference the submodule paths:

- **`pre-tool-use`** — Logs all Bash/PowerShell commands and checks a blocklist of dangerous patterns
- **`post-tool-use`** — Logs file writes and runs quick syntax/lint checks (Python, Node)
- **`stop`** — Creates a session summary and warns if there are staged-but-uncommitted changes
- **`notification`** — Sends Windows notifications when Claude needs input

Hook logs are written to `.claude/hook-log.jsonl` and session summaries to `.claude/sessions/`.

## File Reference

### Root files

| File | Purpose |
|------|---------|
| `README.md` | This file |
| `setup.ps1` | One-time integration script |
| `settings.json` | Baseline permissions and hooks config |
| `CLAUDE.md.template` | Project guidelines template |

### Directories

| Path | Purpose |
|------|---------|
| `commands/` | Slash command definitions (copied to projects) |
| `hooks/` | Automated hook scripts (referenced in-place, not copied) |
| `hooks/lib/` | Shared PowerShell utilities |

## Customization Guide

### Per-project settings

After setup, edit `.claude/settings.json` to:
- Add project-specific permissions (e.g., `Bash(npm run dev)` for a web project)
- Set `CLAUDE_PROJECT_LANG` to "python", "node", or "rust" so hooks can auto-detect syntax checks
- Override `CLAUDE_COMMIT_STYLE` if your project uses a different commit convention

### Adding local overrides

Create `.claude/settings.local.json` (gitignored) for machine-local settings:

```json
{
  "env": {
    "MY_LOCAL_VAR": "value"
  }
}
```

### Project-specific hooks

If you need project-specific hooks, add them to `.claude/settings.json` and store the scripts in your project alongside the standard hooks.

## Troubleshooting

### Setup script fails

- Confirm you're running it from the **project root**, not from inside `.claude-config/`
- Confirm `.claude-config/` exists and contains `setup.ps1`
- Try running with explicit path: `powershell -ExecutionPolicy Bypass -File .claude-config/setup.ps1`

### Hooks not running

- Check that hook paths in `.claude/settings.json` correctly point to `.claude-config/hooks/`
- Ensure hooks have execute permissions: `git update-index --chmod=+x .claude-config/hooks/*.ps1`
- Check `.claude/hook-log.jsonl` for errors

### Submodule issues

Update the submodule:

```powershell
git submodule update --init --recursive
```

Or remove and re-add:

```powershell
git rm .claude-config
rm -r .git/modules/.claude-config
git commit -m "Remove submodule"
git submodule add git@github.com:kiramus/claude-config.git .claude-config
```

## License

This repository is part of the Claude Code ecosystem.
