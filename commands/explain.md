# /explain

Produce a deep explanation of a file or function for someone unfamiliar with the codebase.

## What it does

Reads a file or function and produces a structured explanation covering:
- **Purpose** — Why does this file/function exist? What problem does it solve?
- **Inputs and outputs** — What does it accept and return?
- **Key dependencies** — What other files/modules does it rely on?
- **Non-obvious patterns** — Idioms, conventions, or clever tricks that might confuse a reader
- **Known gotchas** — Bugs, TODOs, edge cases, or performance concerns
- **How it fits in** — Where in the architecture does this live?

## Why use it

This command is useful for:
- **Onboarding** — Understanding unfamiliar parts of the codebase
- **Code review prep** — Getting context before reviewing a file
- **Inheritance** — Understanding code written by others
- **Documentation** — Creating documentation from actual code analysis

## Usage

```
/explain [file or function name]
```

Examples:

```
/explain
```

Explains the current file.

```
/explain src/auth/oauth.ts
```

Explains a specific file.

```
/explain getUserById
```

Explains a specific function (Claude searches for it).

## Output format

The output is structured prose, not a line-by-line walkthrough. It focuses on understanding, not transcription.

Example output structure:

```
## Purpose
This module handles OAuth2 provider integration...

## Key inputs and outputs
Accepts: provider name, redirect URI, scopes
Returns: access token, user profile

## Non-obvious patterns
- Uses lazy initialization for provider configs (stored in memory cache)
- Token refresh is handled automatically on 401 responses

## Known gotchas
- State parameter validation is case-sensitive
- Refresh tokens expire after 30 days (not refreshed automatically)

## Architecture
This sits in the auth layer, called by the login flow and session middleware.
```

**Tip:** Use `/explain` before digging into unfamiliar code. It often saves time and prevents misunderstanding.
