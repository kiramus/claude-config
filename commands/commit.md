# /commit

Create a disciplined commit with proper scoping and message format.

## What it does

1. Checks what's staged (`git diff --staged`)
2. Verifies the scope is coherent — all changes should logically belong together
3. Drafts a commit message matching your project's style (conventional commits or simple imperative)
4. Presents the message for your approval
5. Creates the commit

## Why use it

This command ensures:
- Commits are focused (one logical change per commit)
- Messages follow your project's conventions
- No accidental inclusion of unrelated changes
- No AI/Claude attribution in commits (commits reflect your decision)

## Configuration

Set `CLAUDE_COMMIT_STYLE` in `.claude/settings.json`:

- `"conventional"` (default) — uses Conventional Commits format: `type(scope): description`
  - Examples: `feat(auth): add OAuth2 provider`, `fix(api): handle null responses`, `docs(readme): update installation`
- `"simple"` — uses simple imperative: `Add OAuth2 provider`

## Usage

```
/commit
```

Claude will:
1. Show you what's staged and check if it's coherent
2. Ask you to confirm the scope makes sense (or unstage specific files)
3. Draft a commit message
4. Ask for confirmation before committing
