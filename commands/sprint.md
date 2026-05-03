# /sprint

Plan a focused work session by breaking a goal into ordered tasks with estimates.

## What it does

1. Takes your freeform goal description
2. Asks a clarifying question if the goal is ambiguous
3. Breaks the goal into a numbered, ordered task list
4. Adds time estimates for each task
5. Stores the plan as a session reference

## Why use it

A sprint plan helps:
- Keep focused on a specific objective (avoid scope creep)
- Make progress visible — you can check off tasks as you complete them
- Make intelligent decisions about which tasks are safe to parallelize
- Understand how long the work will take

## Example

```
/sprint Add OAuth2 authentication to the API
```

Claude might produce:

```
## Sprint: Add OAuth2 authentication

1. [ ] Create OAuth2 controller (15 min)
   - Handle /auth/callback redirect
   - Validate state parameter
   - Exchange code for token

2. [ ] Store tokens in database (10 min)
   - Add User.oauth_token column
   - Encrypt sensitive fields
   - Add migration

3. [ ] Add login endpoint (20 min)
   - Generate authorization_url
   - Return login link to client
   - Add tests

4. [ ] Test OAuth2 flow end-to-end (15 min)
   - Set up test account
   - Verify token refresh works
   - Check error cases
```

## Usage

```
/sprint [your goal]
```

After Claude produces the plan, you can:
- Ask to expand or collapse any task
- Start implementing from the top
- Refer back to the plan to stay on track
- Ask for task time estimates as you go

**Tip:** Check off tasks mentally as you complete them (or update the session notes) to stay motivated and oriented.
