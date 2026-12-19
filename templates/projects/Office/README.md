# `Office/` — Work Repositories

Place employer and internal company repositories inside this folder.

## Layout & Naming

- Single organization: clone directly into `Office/<repo-name>`.
- Multiple teams or organizations: group as `Office/<org-or-team>/<repo-name>`.
- Keep folder names aligned with the remote repository name.

## Separate Git Identity (`includeIf`)

Before committing inside any work repository, create `~/.gitconfig-office`:

```ini
[user]
	name = Your Work Name
	email = you@company.com
```

Then include it from `~/.gitconfig`:

```ini
[includeIf "gitdir:~/Documents/Projects/Office/"]
	path = ~/.gitconfig-office
```

Verify inside a work repo:

```bash
git config user.email
```

## Rules & Security

- **Confidentiality:** Never copy company code, schemas, credentials, or internal docs into `Personal/`, `Freelance/`, `Lab/`, or public services.
- **Secrets:** Use local `.env` files or the company's approved secret manager. Never commit API keys, certificates, or production data dumps.
- **Git hygiene:** Follow team branch, commit, and PR review rules. Avoid force-pushing shared branches.
- **AI agents:** See [`AGENTS.md`](./AGENTS.md) for default safety rules in this folder.
- **Separate SSH host (optional):** If work uses a distinct SSH key, configure a host alias in `~/.ssh/config` so it does not conflict with personal accounts.
