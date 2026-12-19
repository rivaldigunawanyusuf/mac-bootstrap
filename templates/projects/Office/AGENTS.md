# Office Workspace Rules

These rules apply to every repository inside `~/Documents/Projects/Office/`. Repository-specific `AGENTS.md` or `CLAUDE.md` files take precedence where more specific.

## Security & Confidentiality
- Never copy, move, or publish company code, configuration, or data outside `Office/` (especially into `Personal/`, `Freelance/`, or `Lab/`).
- Never print, log, or commit secrets, tokens, passwords, private keys, or customer/production data.
- Ask for explicit confirmation before any destructive action (database migrations, deleting cloud resources, broad `DELETE`/`DROP`, or force pushes).

## Git & Identity
- Confirm commits use the work email (`git config user.email`). If it still resolves to a personal email, stop and remind the user to configure `~/.gitconfig-office` with `includeIf`.
- Do not run `git push`, `git push --force`, open PRs, or merge without explicit instruction.

## Engineering Standards
- Match each repository's existing architecture, linter, formatter, naming, and test conventions.
- Keep edits minimal and scoped to the request; avoid unrequested refactors.
- Run relevant checks (tests, typecheck, lint, or build) before reporting completion.
