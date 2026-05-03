# /cleanup

Audit a file or directory for dead code, debug statements, and other cleanup opportunities.

## What it does

Performs a **non-destructive audit** and reports:
- **Dead code** — Unreferenced functions, exports, or variables that can be removed
- **Duplicated logic** — Code that appears multiple times and could be extracted to a helper
- **Debug artifacts** — `console.log`, `debugger`, `print()` statements left in production code
- **Stale comments** — TODO, FIXME, HACK, XXX comments that are outdated or unclear
- **Formatting inconsistencies** — Spacing, indentation, or style that doesn't match the project

## Why non-destructive

This command produces a **report only**. It does NOT auto-apply changes because:
- Auto-cleanup of unfamiliar code is risky (might remove something important)
- You should review each suggestion and decide what to fix
- Some "dead code" might be intentional (legacy API, backwards compatibility)

After reviewing the report, you can ask Claude to fix specific items.

## Usage

```
/cleanup
```

Audits the current file.

```
/cleanup src/
```

Audits a directory (reports findings by file).

```
/cleanup src/utils/auth.ts
```

Audits a specific file.

## Output format

The report is organized by file and category:

```
## src/utils/auth.ts

### Dead code
- Line 34: Function `validateTokenFormat` is never called
- Line 78: Export `TokenConfig` is not used anywhere

### Debug artifacts
- Line 12: console.log("TOKEN_STATE: ", state)

### Stale comments
- Line 45: TODO Fix refresh token expiry handling (comment from 2021, likely resolved)

### Duplicated logic
- Lines 18–25 and 62–69: Token validation logic appears twice (could extract helper)
```

## Next steps

Once you have the report:

1. Review each finding
2. Ask Claude to remove dead code, fix duplicate logic, or clean up debug statements
3. Keep useful comments or mark them resolved if they're outdated

**Tip:** Run `/cleanup` regularly (e.g., before submitting a PR) to keep the code clean and readable.
