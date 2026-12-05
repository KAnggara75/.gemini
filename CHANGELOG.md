# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.3.1] - 2026-12-05

### Added
- `README.md` with repository structure, custom skills, setup instructions, and security notes.
- `.github/workflows/secret-scan.yml` using Gitleaks for automated secret scanning on `main`.
- `.github/workflows/codeql.yml` configured for `python` and `actions` analysis.
- `SECURITY.md` with supported branch, secret protection, and private reporting guidelines.

### Changed
- Ignored `config/node_modules/` in `.gitignore`.
- Enforced workspace boundary transparency rules and recorded `ADR-025`.

## [1.3.0] - 2026-11-30

### Added
- Model name shortener (`G3.8F-L`, `G4C-L`, `G4H-XH`, `Sonet 4.6`, `GPT 120B`) and agent mode badge in `antigravity-cli/statusline.sh`.
- Dynamic git state symbols (`✓`, `*`, `⇡`, `⇣`, `⇅`) with clean/dirty color coding.
- Right-aligned quota/context usage (`ctx: <PCT>%`) and XHigh effort suffix (`-XH`).

## [1.2.0] - 2026-11-26

### Added
- Tracked `rtk` configuration files and linked via `install.sh` (`ADR-017`).
- Tracked shared `.obsidian` vault configs and `hidden-folders-access` plugin (`ADR-018`).

## [1.1.0] - 2026-11-13

### Added
- `ka-review` skill for Bitbucket PR links and Java/Go diff audits (`ADR-016`).
- Obsidian-compatible relative markdown links across `.context/` and `AGENTS.md`.

### Changed
- Separated PR creation (`ka-pr`) from code review guidelines (`ka-review`).

## [1.0.0] - 2026-10-26

### Added
- Root `AGENTS.md` as the primary workspace guideline entry point.
- Centralized `.context/` directory (`PROJECT_CONTEXT.md`, `ARCHITECTURE.md`, `CODEBASE_MAP.md`, `DECISIONS.md`, `TODO.md`).

### Changed
- Migrated legacy root-level context documentation into `.context/`.

## [0.7.0] - 2026-09-14

### Added
- Multi-account Google switcher CLI (`agy-switch-account` / `swagy`) and `java-dev-lead` subagent (`ADR-012`, `ADR-013`).

## [0.6.0] - 2026-09-10

### Added
- Sanitized Postman and Jira MCP server templates in `config/mcp_config.json` (`ADR-010`).

## [0.5.0] - 2026-09-01

### Added
- `ka-pr` skill for on-premise Bitbucket Server pull request automation.
- `notify-decision` hook script and sound triggers on `ask_question` / unallowed shell commands.

## [0.4.0] - 2026-08-15

### Added
- `ka-git-commit` skill with file-by-file atomic commits and instant modes (`commit A`, `commit B`).
- `ka-del-conversation` skill for inspecting and cleaning Antigravity conversation databases.
- `ka-context` skill for bootstrapping `.context/` project memory.

## [0.3.1] - 2026-08-05

### Fixed
- Handled cleanup arguments, exit states, and empty input in `antigravity-cli/statusline.sh`.

## [0.3.0] - 2026-08-01

### Added
- `install.sh` setup and symlink orchestrator for `~/.gemini/` and `~/.agents/`.
- Sanitized `config/config.json`, `config/mcp_config.json`, and `antigravity-cli/settings.json`.

## [0.2.0] - 2026-07-25

### Added
- `antigravity-cli/statusline.sh` and `antigravity-cli/title.sh` for tmux statusline and window title integration.

## [0.1.0] - 2026-07-20

### Added
- Initial repository setup, `.gitignore` rules, and RTK `BeforeTool` hook.
