# Contributing to .gemini

Thank you for your interest in contributing! Please follow these guidelines to keep the repository clean, secure, and consistent.

## Getting Started

1. Fork the repository and clone it locally.
2. Create a new branch from `main` (e.g., `feat/my-skill` or `fix/statusline-bug`).
3. Make your changes and test them locally using `./install.sh`.

## Commit Guidelines

This repository follows [Conventional Commits](https://www.conventionalcommits.org/):

- `feat:` — New features or skills
- `fix:` — Bug fixes
- `docs:` — Documentation updates
- `chore:` — Maintenance, configs, or tooling
- `refactor:` — Code refactoring without behavior changes
- `ci:` — GitHub Actions or workflow updates

## Security & Privacy

- **Never** commit API keys, tokens, passwords, or personal credentials.
- Keep `config/config.json` and `config/mcp_config.json` sanitized; local overrides are protected via `git update-index --skip-worktree`.
- All pull requests to `main` are automatically scanned by Gitleaks and CodeQL.

## Pull Requests

1. Ensure your changes adhere to the [Code of Conduct](CODE_OF_CONDUCT.md).
2. Fill out the [Pull Request Template](.github/PULL_REQUEST_TEMPLATE.md).
3. Request a review from the repository maintainer.
