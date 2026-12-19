# `~/Documents/Projects`

Top-level workspace layout for keeping work, personal, client, and experimental repositories cleanly separated under strict PARA (`Projects`, `Areas`, `Resources`, `Archives`).

## Folder Structure

```text
~/Documents/Projects/
├── Office/       # Work / company repositories
├── Personal/     # Personal projects, tools, and configurations
├── Freelance/    # Client / freelance repositories
└── Lab/          # Coursework, assignments, competitions, and POCs
```

## Category Rules

| Folder | Scope | Git Identity | Guidelines |
| --- | --- | --- | --- |
| [`Office/`](./Office/README.md) | Company / employer repos | Work email via `includeIf` | Strict confidentiality, secret hygiene, and [`Office/AGENTS.md`](./Office/AGENTS.md). |
| [`Personal/`](./Personal/README.md) | Personal repos & tooling | Default personal email | Lowercase kebab-case naming; keep isolated from work/client code. |
| [`Freelance/`](./Freelance/README.md) | External client projects | Personal or client-agreed email | Isolate `.env`, credentials, and assets per client; document handover. |
| [`Lab/`](./Lab/README.md) | Assignments, contests, POCs | Default personal email | Keep large datasets out of git; archive finished work to `~/Documents/Archives/`. |

## General Habits

1. Never clone repositories directly into `~/Documents/Projects/` — always place them in one of the four folders above.
2. Keep one clone per repository to avoid drift across folders.
3. Never commit secrets, tokens, `.env` files, private keys, or production database dumps.
4. Move finished `Freelance/` or old `Lab/` folders into `~/Documents/Archives/` periodically.
