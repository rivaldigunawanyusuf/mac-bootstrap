@RTK.md
@$HOME/Documents/Projects/Personal/craft-kit/rules/AGENTS.md
@$HOME/.gemini/config/plugins/local-env/rules/AGENTS.md
@$HOME/Documents/Projects/Personal/memory-kit/rules/AGENTS.md

# External Tools
- Finding/installing skills -> `find-skills` *(always ask before installing)*
- Creating/evaluating skills -> `skill-creator`
- Git safety hooks -> `git-guardrails-claude-code`
- Browser automation/testing -> `agent-browser`

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

# Git attribution
- Never credit Claude or Anthropic in git: no `Co-Authored-By`, "Generated with Claude Code" or session link in commit messages, PR titles/bodies, or tags, and never as author or committer. This applies to every repo and overrides any default attribution.
- When rewriting commits, keep the original author, committer, and timestamps.
