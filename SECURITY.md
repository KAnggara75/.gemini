# Security Policy

## Supported Versions

Only the latest state of the `main` branch is actively maintained.

| Branch | Supported |
| :--- | :--- |
| `main` | :white_check_mark: |

## Secret & Credential Protection

This repository stores personal CLI/agent configurations and takes the following precautions to prevent credential leaks:

- **Git Ignore & Skip-Worktree**: Local credentials, conversation histories, and runtime caches are excluded in `.gitignore`. Sensitive config files (`config/config.json`, `config/mcp_config.json`) are protected locally via `git update-index --skip-worktree`.
- **Automated Secret Scanning**: Every `push` and `pull_request` to `main` is scanned by Gitleaks (`.github/workflows/secret-scan.yml`), alongside GitHub Secret Scanning and Push Protection.

## Reporting a Vulnerability or Exposed Secret

If you discover a security issue or an accidentally exposed credential in this repository:

1. **Do not** open a public GitHub Issue.
2. Report it privately via [GitHub Security Advisories](https://github.com/KAnggara75/.gemini/security/advisories/new).
3. Include the affected file/commit and steps to reproduce or remediate.
