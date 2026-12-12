# Codebase Navigation Map

## Root Repository (`/`)
- **Responsibility**: Repositori dotfile, konfigurasi global, hook otomatisasi, integrasi MCP, dan custom skills untuk runtime Google Antigravity (CLI, IDE, Core).
- **Entry / Key Files**:
  - [`install.sh`](../install.sh) — Installer dan symlink orchestrator dari repository ke `~/.gemini/`, `~/.agents/`, dan `~/.local/bin`.
  - [`GEMINI.md`](../GEMINI.md) — Workspace guidelines, aturan RTK, dan panduan Context7 MCP.
  - [`settings.json`](../settings.json) — Konfigurasi root Antigravity (autentikasi dan lifecycle hooks `BeforeTool`).
  - [`memory.jsonl`](../memory.jsonl) — Persistensi memory graf lokal untuk MCP server `@modelcontextprotocol/server-memory`.
- **Dependencies**: Bash, Python 3, `jq`, `rtk`, `tmux`, Homebrew.
- **Consumers**: Developer environment, Antigravity CLI, Antigravity IDE.

---

## `antigravity-cli/`
- **Responsibility**: Pengaturan khusus terminal CLI, pemantau statusline tmux, dan updater judul jendela.
- **Entry / Key Files**:
  - [`antigravity-cli/settings.json`](../antigravity-cli/settings.json) — Whitelist perizinan tool/command (`permissions.allow`), trusted workspaces, model AI, dan path command runner.
  - [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) — Script statusline responsif (`COLS >= 120` split rata kiri-kanan dengan kalkulasi lebar visual emoji via `python3`, `80-119` 2-baris, `< 80` ringkas); memonitor status state & badge agent mode (`[accept]`/`[bypass]`/`[auto]`), model name shortener (`G3.8F-L`, `G4C-L`, `G4H-XH`, `Sonet 4.6`, `GPT 120B`), git dynamic state indicator (`✓`, `*`, `⇡`, `⇣`, `⇅` dengan color coding clean/dirty), context usage text minimalis (`ctx: <PCT>%`), persentase 5-hour quota & waktu reset lokal (`🕒 HH:MM`), task/subagent count, self-healing symlink, dan notifikasi audio prompt.
  - [`antigravity-cli/title.sh`](../antigravity-cli/title.sh) — Script formatting judul jendela terminal / tmux pane berbasis agent state dan nama workspace.
- **Dependencies**: `jq`, `python3`, `afplay` (macOS), `osascript`, `bc`, `sqlite3`, `tmux`.
- **Consumers**: Developer terminal environment.

---

## `config/`
- **Responsibility**: Konfigurasi global lintas tool Gemini / Antigravity, plugin, manifest impor, dan konfigurasi Model Context Protocol (MCP).
- **Entry / Key Files**:
  - [`config/config.json`](../config/config.json) — Konfigurasi user tingkat lanjut (lebar percakapan, tema, remote control hostname, dan unsandboxed permissions).
  - [`config/mcp_config.json`](../config/mcp_config.json) — Pendaftaran dan konfigurasi runtime MCP server (`context7`, `podman-mcp`, `git`, `memory`, `filesystem`, `k8s-mcp-server`, `postman`, `jira`).
  - [`config/agents/devops/agent.md`](../config/agents/devops/agent.md) — Definisi custom subagent role DevOps.
  - [`config/agents/code-reviewer/agent.md`](../config/agents/code-reviewer/agent.md) — Definisi custom subagent role Senior Code Reviewer (Java & Go).
  - [`config/agents/java-dev-lead/agent.md`](../config/agents/java-dev-lead/agent.md) — Definisi custom subagent role Java Tech Lead & Senior Architect (Quarkus, Spring Boot, Kafka, Reactive, DDD).
  - `config/import_manifest.json` — Manifest pelacakan instalasi plugin eksternal (misal: `antigravity-cli-wakatime`).
  - `config/plugins/` — Direktori plugin modular Antigravity CLI.
- **Dependencies**: `bunx`, binary MCP server lokal, API remote endpoint Context7.
- **Consumers**: Antigravity core engine dan MCP client gateway.

---

## `hooks/`
- **Responsibility**: Lifecycle hook scripts yang di-trigger sebelum eksekusi tool.
- **Entry / Key Files**:
  - [`hooks/rtk-hook-gemini.sh`](../hooks/rtk-hook-gemini.sh) — Intersepsi perintah shell `run_command` / `run_shell_command`, memeriksa izin allowlist, membunyikan notifikasi audio sistem untuk perintah yang memerlukan konfirmasi, dan meneruskan ke `rtk hook gemini`.
  - [`hooks/notify-decision.sh`](../hooks/notify-decision.sh) — Menangani trigger event `ask_question` untuk memutar audio notifikasi sistem `Glass.aiff` dan menampilkan banner macOS.
- **Dependencies**: `rtk`, `jq`, `afplay`, `osascript`.
- **Consumers**: Antigravity runtime hook runner (`BeforeTool`).

---

## `.obsidian/`
- **Responsibility**: Konfigurasi workspace dan vault viewer Obsidian untuk eksplorasi dokumentasi arsitektur dan relasi dokumen.
- **Entry / Key Files**:
  - [`.obsidian/graph.json`](../.obsidian/graph.json) — Konfigurasi warna, gaya node, dan filtering Obsidian Graph View (path `.context`, `config`, `skills`).
  - [`.obsidian/community-plugins.json`](../.obsidian/community-plugins.json) — Daftar plugin komunitas aktif (`hidden-folders-access`).
  - [`.obsidian/plugins/hidden-folders-access/data.json`](../.obsidian/plugins/hidden-folders-access/data.json) — Whitelist folder `.context` agar terbaca dan diindeks oleh Obsidian Graph View.
- **Dependencies**: Aplikasi Obsidian Desktop.
- **Consumers**: Developer note/graph exploration.

---

## `rtk/`
- **Responsibility**: Konfigurasi terpusat untuk Rust Token Killer (RTK) CLI proxy, filter peringkasan terminal, dan task delegasi model sekunder.
- **Entry / Key Files**:
  - [`rtk/config.toml`](../rtk/config.toml) — Pengaturan pelacakan, telemetry, output display, dan batasan grep/status.
  - [`rtk/filters.toml`](../rtk/filters.toml) — Rule filter kustom global untuk perintah terminal.
  - [`rtk/pipeline.toml`](../rtk/pipeline.toml) — Definisi pipeline delegasi AI (`rtk:delegate-reads`) dan binding upstream model (`gemini-3.5-flash-lite` via `GEMINI_API_KEY_RTK`).
- **Dependencies**: Binary `rtk`, Google Generative AI API (`gemini-3.5-flash-lite`).
- **Consumers**: Terminal developer, shell hooks (`rtk-hook-gemini.sh`), delegasi CLI (`rtk bulk-read`, `rtk code-write`).

---

## `skills/`
- **Responsibility**: Koleksi modul prosedur operasional terstandarisasi (*agent runbooks*).
- **Sub-Modul**:
  - [`skills/ka-git-commit/SKILL.md`](../skills/ka-git-commit/SKILL.md) — Runbook pembuatan pesan Conventional Commit dengan prioritas atomic commit per-file (1 per 1), auto-commit 1 file, dan direct trigger mode (Mode A vs Mode B).
  - [`skills/ka-pr/SKILL.md`](../skills/ka-pr/SKILL.md) — Runbook pembuatan Pull Request otomatis ke Bitbucket Server On-Premise berbasis Git remote aktif tanpa hardcoding.
  - [`skills/ka-review/SKILL.md`](../skills/ka-review/SKILL.md) — Runbook review kode & PR quality gatekeeper (`v2.0.0`) untuk Java (Quarkus/Spring Boot/Kafka/REST Client), Go, dan cross-service PRs (Bitbucket, GitLab, GitHub) dengan safety boundary, token-aware context, dan output terstruktur.
  - [`skills/ka-del-conversation/SKILL.md`](../skills/ka-del-conversation/SKILL.md) — Utilitas CLI ([`clean-conversations.sh`](../skills/ka-del-conversation/clean-conversations.sh)) dan script Python untuk inspeksi serta pembersihan database percakapan lama Antigravity/IDE/CLI.
  - [`skills/ka-context/SKILL.md`](../skills/ka-context/SKILL.md) — Bootstrap project memory dan arsitektur repository.
- **Dependencies**: Git, Python 3, `sqlite3`, `curl`.
- **Consumers**: User prompt, slash commands (`/ka-git-commit`, `/ka-pr`, `/ka-review`, `/ka-del-conversation`, `/ka-context`).
