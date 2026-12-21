# AGENTS.md — Workspace Guidelines & Architecture Entry

Selamat datang di repositori `.gemini`. File ini adalah panduan utama bagi AI pair programmer dan subagent yang bekerja di repositori ini.

---

## 1. Quick Navigation & Project Memory (`.context/`)

Baseline memory proyek, arsitektur, dan keputusan teknis tersimpan rapi di dalam direktori `.context/`:

- [`.context/PROJECT_CONTEXT.md`](.context/PROJECT_CONTEXT.md) — Gambaran umum tujuan sistem, batasan domain, aktor utama, dan environment runtime.
- [`.context/ARCHITECTURE.md`](.context/ARCHITECTURE.md) — Diagram arsitektur komponen, alur request/data flow, model konkurensi, dan mitigasi file write.
- [`.context/CODEBASE_MAP.md`](.context/CODEBASE_MAP.md) — Peta modul, responsibilitas per direktori, ketergantungan internal/eksternal, dan konsumen.
- [`.context/DECISIONS.md`](.context/DECISIONS.md) — Architecture Decision Records (ADR) historis (*append-only*).
- [`.context/TODO.md`](.context/TODO.md) — Daftar technical debt, pekerjaan tertunda, dan catatan perbaikan.

---

## 2. Core Operational Rules

### RTK (Rust Token Killer)
- Token-optimized CLI proxy aktif via hook untuk menghemat 60–90% token pada operasi dev.
- Perintah shell standar (`git status`, `ls`, `grep`, dll.) otomatis diproses lewat `rtk <cmd>`.
- Gunakan `rtk proxy <cmd>` untuk eksekusi perintah mentah tanpa filter jika diperlukan.

### Context7 MCP
- **Wajib gunakan Context7 MCP** (`resolve-library-id` → `query-docs`) terlebih dahulu saat mencari dokumentasi, sintaks API, konfigurasi, migrasi versi, debugging spesifik library, framework, SDK, CLI tool, atau cloud service — jangan menebak dari ingatan atau langsung mengandalkan web search jika tersedia di Context7.

### Workspace Skills Catalog
Skill tersimpan di `skills/` dan disinkronkan ke `~/.agents/skills/`, `~/.gemini/antigravity-cli/skills/`, dan `~/.gemini/config/skills/`:
- **`ka-git-commit`**: Conventional Commit generator & runner (mendukung mode instan `commit A` / `commit 1/1` dan `commit B` / `commit all`).
- **`ka-pr`**: Otomasi pembuatan Pull Request ke Bitbucket Server On-Premise via REST API.
- **`ka-review`**: Code reviewer & PR quality gatekeeper (Java/Quarkus/Spring Boot/Kafka/Go) dengan audit NPE, thread safety, memory leak, dan actionable diffs.
- **`ka-del-conversation`**: Utilitas inspeksi dan pembersihan database histori percakapan Antigravity/CLI/IDE via Python & SQLite.
- **`ka-context`**: Bootstrap project memory, arsitektur sistem, ADR, dan pelacakan technical debt ke direktori `.context/`.

---

## 3. Project & Dotfile Rules

- **Workspace Boundary & Transparency**:
  - **DILARANG KERAS** melakukan modifikasi, penambahan, atau penghapusan file/konfigurasi secara diam-diam tanpa sepengetahuan user.
  - **Wajib Meminta Review & Persetujuan**: Jika ada kebutuhan untuk mengubah, membuat, atau menyentuh file di luar direktori workspace/project aktif saat ini (misal: di `$HOME`, `~/.config/`, root `/`, dotfiles sistem lain, atau repositori lain), jelaskan alasan dan dampak perubahannya secara transparan, lalu minta konfirmasi/review eksplisit dari user terlebih dahulu sebelum mengeksekusi.
- **Source of Truth**: File di dalam repositori ini adalah *single source of truth*. Selalu jalankan `./install.sh` untuk menyinkronkan konfigurasi ke `~/.gemini/` dan `~/.agents/`.
- **Sensitive Configurations**:
  - `antigravity-cli/settings.json` dilacak di git publik dan diproteksi oleh *self-healing symlink* di `statusline.sh`.
  - `config/config.json` dan `config/mcp_config.json` dilindungi dari kebocoran lokal via `git update-index --skip-worktree`.
  - Token kredensial lokal (`oauth_creds.json`, `~/.gemini/accounts/`) tidak boleh dilacak ke repositori publik.

---

## 4. Delivery Standards
- Gunakan Conventional Commits: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `perf`, `ci`.
- Utamakan implementasi lokal (*contained*) daripada menambah runtime dependency pihak ketiga.
- **Java Build Standard**: Untuk project Java, selalu gunakan `./mvnw clean package -DskipTests` alih-alih `compile`.
- **Interactive Confirmation Rule**: Jika ada pertanyaan *yes/no* (atau konfirmasi pilihan), **selalu panggil tool `ask_question`** dengan opsi jawaban yang jelas (misalnya `Yes` dan `No`; UI akan otomatis menambahkan opsi `Other` / *write in*) — jangan hanya menulis opsi sebagai teks biasa.
