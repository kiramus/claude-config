# /review

Run a pre-PR self-review checklist on your changes.

## What it does

1. Analyzes all commits on your branch that aren't on `main`
2. Reviews changes across several categories
3. Produces a tiered report: **blockers** (must fix before PR), **warnings** (should review), **suggestions** (nice to have)

## What it checks

- **Correctness** — Logic errors, edge cases, off-by-one bugs
- **Test coverage** — Whether new code has tests, whether tests are comprehensive
- **Security** — Credential handling, input validation, SQL injection risks, CORS policy
- **Debug artifacts** — `console.log`, `debugger`, `TODO` comments, commented-out code
- **Dependencies** — Unused imports, circular dependencies, version conflicts
- **Documentation** — Missing/outdated docstrings, README updates needed, API contract changes
- **Commits** — Coherence, message quality, avoiding too-large commits

## Tiers

- 🔴 **Blockers** — Fix these before opening a PR
  - Security vulnerabilities
  - Test failures
  - Syntax errors
  - Missing critical tests

- 🟡 **Warnings** — Review before merging
  - Incomplete test coverage
  - Overly broad changes
  - Unresolved TODOs in production code
  - Debug statements left in

- 🟢 **Suggestions** — Consider addressing
  - Code style inconsistencies
  - Performance improvements
  - Documentation gaps
  - Refactoring opportunities

## Usage

```
/review
```

The output is a report. You can then ask Claude to fix specific items or discuss findings.

**Note:** This is a code review tool, not a replacement for human review. Always have your changes reviewed by a team member before merging.
