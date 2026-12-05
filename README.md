# .gemini

Personal configuration, workspace guidelines, and custom skills for **Gemini** and **Antigravity CLI**.

## Structure

- **`antigravity-cli/`** — Antigravity CLI settings (`settings.json`), custom statusline (`statusline.sh`), and terminal title hook (`title.sh`).
- **`config/`** — Shared configuration templates (`config.json`, `mcp_config.json`).
- **`skills/`** — Custom agent skills synced to `~/.agents/skills/`, `~/.gemini/antigravity-cli/skills/`, and `~/.gemini/config/skills/`:
  - `ka-context` — Bootstrap project memory and architectural documentation into `.context/`.
  - `ka-del-conversation` — Inspect and clean up Antigravity conversation history databases.
  - `ka-git-commit` — Conventional Commit generator and atomic commit runner.
  - `ka-pr` — Automated Pull Request creation for on-premise Bitbucket Server.
  - `ka-review` — Code reviewer and PR quality gatekeeper (Java & Go).
- **`.context/`** — Project memory, architecture notes, ADRs, and TODOs.
- **`AGENTS.md` / `GEMINI.md`** — Workspace operational rules and delivery standards.
- **`install.sh`** — Syncs repository configs and symlinks into `~/.gemini/` and `~/.agents/`.

## Setup & Sync

Run the install script from the repository root to link configurations and skills:

```bash
./install.sh
```

## Security & Privacy

- Local credentials, conversation histories, and runtime caches are excluded via `.gitignore`.
- `config/config.json` and `config/mcp_config.json` are protected from accidental secret leaks using `git update-index --skip-worktree`.
