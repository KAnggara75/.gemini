# Architecture Decision Records (ADR)

Dokumen ini mencatat keputusan-keputusan arsitektur penting yang diambil dalam pengembangan repositori `.gemini`. Format bersifat **append-only** (dilarang menimpa atau menghapus keputusan yang telah disetujui sebelumnya).

---

## ADR-001: Sanitasi Konfigurasi Publik dan Perlindungan Git Worktree

- **Status**: Accepted
- **Date**: 2026-09-02
- **Source**: Developer request & Git history commit `16ebfd9` / `3924888`
- **Context**: File konfigurasi runtime seperti `config/config.json` dan `config/mcp_config.json` mengandung hostname mesin lokal dan konfigurasi internal yang rentan bocor saat repositori di-push ke GitHub publik.
- **Decision**: Menghapus hostname lokal hardcoded dan mengosongkan permission grants default pada file git, serta menggunakan `git update-index --skip-worktree` pada `install.sh` untuk file konfigurasi lokal.
- **Consequences**: Konfigurasi lokal di mesin pengembang tetap aktif tanpa risiko bocor atau ter-commit secara tidak sengaja ke publik.

---

## ADR-002: Notifikasi Suara Sistem macOS pada Permintaan Keputusan Agent

- **Status**: Accepted
- **Date**: 2026-09-09
- **Source**: Developer request & Git history commit `5a43f69` / `5d33396` / `c032c0d`
- **Context**: Developer membutuhkan penanda suara yang jelas saat agent berhenti dan memerlukan interaksi/keputusan (baik prompt perizinan shell command yang belum di-whitelist maupun tool `ask_question`).
- **Decision**: Mengintegrasikan `afplay /System/Library/Sounds/Glass.aiff` dan `osascript display notification` pada hook `BeforeTool` (`notify-decision.sh`, `rtk-hook-gemini.sh`) serta pada `statusline.sh` dengan debounce rate-limit 4 detik.
- **Consequences**: Setiap kali prompt konfirmasi atau dialog pilihan muncul, pengembang segera mendapat sinyal audio tanpa memblokir rendering proses terminal.

---

## ADR-003: Prioritas Atomic Commit (1 per 1) dan Direct Mode Trigger pada `ka-git-commit`

- **Status**: Accepted
- **Date**: 2026-09-13
- **Source**: Developer request & Git history commit `f1a24dd`
- **Context**: Menyajikan commit gabungan untuk banyak file menyulitkan review dan proses revert. Selain itu, proses konfirmasi interaktif memakan waktu ketika developer sudah mengetahui mode yang diinginkan.
- **Decision**: Menjadikan Mode A (commit atomic per-file satu per satu) sebagai rekomendasi utama default, mengotomasi auto-commit jika hanya 1 file berubah, dan mendukung direct mode triggers (misal: `commit A`, `commit 1/1`, `commit B`, `commit all`) yang langsung mengeksekusi commit secara instan tanpa dialog konfirmasi.
- **Consequences**: Riwayat git lebih bersih, terstruktur rapi per komponen file, dan alur commit jauh lebih cepat bagi developer.

---

## ADR-004: Self-Healing Symlink dan Indikator Status Sinkronisasi pada Statusline

- **Status**: Accepted
- **Date**: 2026-09-13
- **Source**: Developer request & Git history commit `9f00fda` / `de7c268`
- **Context**: Antigravity CLI menggunakan operasi atomic write (`rename()`) saat memperbarui perizinan, yang secara otomatis memutus symbolic link `settings.json` dan menjadikannya file reguler mandiri sehingga konfigurasi repo tertinggal.
- **Decision**: Menanamkan *self-healing watcher* di background subshell `statusline.sh` untuk mendeteksi pemutusan link, menyalin izin terbaru ke repo, dan memulihkan symlink secara otomatis, serta menampilkan badge status `🔗 synced` atau `⚠️ unsynced` pada statusline terminal.
- **Consequences**: Integritas dotfile terjaga secara real-time tanpa perlu intervensi manual dari developer.

---

## ADR-005: Indikator Real-Time Skill dan MCP pada Terminal Statusline

- **Status**: Accepted
- **Date**: 2026-09-13
- **Source**: Developer request & Git history commit `de7c268`
- **Context**: Pengembang ingin mengetahui secara transparan di terminal apakah agent saat ini sedang mengeksekusi skill tertentu atau sedang mengakses server MCP eksternal.
- **Decision**: Mengekstrak invocations skill dan MCP tool calls dari log transkrip percakapan terakhir dan menampilkannya di statusline baris pertama (`⚡ <skill>` dan `🔌 <mcp>`), serta menampilkan tanda strip `-` saat tidak ada skill atau MCP yang aktif di turn tersebut.
- **Consequences**: Visibilitas eksekusi agent meningkat drastis dengan overhead I/O minimal berkat sistem file caching 2 detik.

---

## ADR-006: Penghapusan Visual Badge Synced dari Statusline Layout

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Developer request
- **Context**: Badge visual `🔗 synced` / `⚠️ unsynced` di baris kedua statusline tidak memberikan nilai tambah yang signifikan karena mekanisme self-healing symlink di latar belakang sudah berjalan secara otomatis dan senyap.
- **Decision**: Menghapus variabel dan badge visual `${SYNC_FMT}` dari layout statusline terminal, tetapi tetap mempertahankan proses self-healing symlink di background watcher `statusline.sh`.
- **Consequences**: Layout baris statusline lebih ringkas, fokus pada metrik inti (context window, artifacts, subagents, background tasks, sandbox state), tanpa mengurangi keandalan sinkronisasi dotfile.

---

## ADR-007: Isolasi Hook dan Eliminasi Duplikasi Audio Notifikasi

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Developer request
- **Context**: Suara notifikasi sistem macOS (`Glass.aiff`) terdengar berulang/ganda saat prompt interaksi user muncul karena `ask_question` ditangani bersamaan oleh `rtk-hook-gemini.sh` dan `notify-decision.sh`.
- **Decision**: Mengisolasi penanganan `ask_question` secara eksklusif ke [`hooks/notify-decision.sh`](../hooks/notify-decision.sh) dan menghapus handler `ask_question` dari [`hooks/rtk-hook-gemini.sh`](../hooks/rtk-hook-gemini.sh) sehingga `rtk-hook-gemini.sh` murni memproses perintah terminal (`run_command` / `run_shell_command`).
- **Consequences**: Audio prompt hanya berbunyi satu kali secara presisi setiap kali agent memerlukan keputusan atau masukan dari developer.

---

## ADR-008: Standarisasi Bahasa Inggris pada Definisi Subagent dan Custom Skills

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Developer request
- **Context**: Definisi agent dan custom skill sebelumnya mencampurkan bahasa Indonesia dan bahasa Inggris, yang berpotensi menimbulkan ambiguitas semantik saat dievaluasi oleh LLM foundation model internasional.
- **Decision**: Menstandardisasi seluruh instruksi sistem, frontmatter deskripsi, dan runbook operasional pada subagent (`config/agents/`) dan custom skill (`skills/`) ke dalam bahasa Inggris profesional.
- **Consequences**: Interoperabilitas instruksi meningkat, pemahaman model lebih konsisten, dan format laporan menjadi seragam di seluruh surface Antigravity.

---

## ADR-009: Spesialisasi Subagent Code Reviewer untuk Java Quarkus & Golang

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Developer request
- **Context**: Pengembang memerlukan automated code review mendalam khusus untuk ekosistem Java (Quarkus, Kafka SmallRye Reactive Messaging, MicroProfile REST Client) dan Golang, dengan fokus utama pada deteksi kebocoran memori (OOM), mitigasi NullPointerException (NPE), konkurensi aman, serta penegakan prinsip DRY.
- **Decision**: Mengonfigurasi subagent mandiri `code-reviewer` di [`config/agents/code-reviewer/agent.md`](../config/agents/code-reviewer/agent.md) yang mengintegrasikan checklist audit NPE, unboxing trap, reactive stream backpressure, REST client socket cleanup, dan MapStruct/shared handlers DRY enforcement.
- **Consequences**: Analisis kode Java dan Go dapat didelegasikan secara terisolasi tanpa membebani context window percakapan utama, menghasilkan laporan review terstruktur dengan klasifikasi severity (Blocker, Major, Minor, Suggestion).

---

## ADR-010: Integrasi Postman dan Jira MCP Server dengan Sanitasi Git Otomatis

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Developer request
- **Context**: Pengembang memerlukan akses terpadu langsung dari Antigravity ke koleksi Postman API (workspaces, collections, environments) serta tiket Atlassian Jira, namun token API (`POSTMAN_API_KEY`, `JIRA_API_TOKEN`) tidak boleh bocor ke git repository publik.
- **Decision**: Mendaftarkan MCP server `postman` (`@postman/postman-mcp-server`) dan `jira` (`mcp-jira`) ke dalam [`config/mcp_config.json`](../config/mcp_config.json). Menggunakan mekanisme staging ganda untuk me-record versi template placeholder (`YOUR_POSTMAN_API_KEY`, `YOUR_JIRA_API_TOKEN`) ke git index sementara file fisik di mesin lokal tetap menyimpan secret aktif dan dilindungi oleh `git update-index --skip-worktree`.
- **Consequences**: Agent dapat mengeksekusi operasi Postman dan Jira secara langsung di mesin lokal tanpa ada risiko kebocoran kredensial saat repositori di-commit atau di-push ke GitHub.

---

## ADR-011: Migrasi Jira MCP Server ke Package Modern REST API v3

- **Status**: Accepted
- **Date**: 2026-09-14
- **Source**: Codebase evidence & developer validation
- **Context**: Package `mcp-jira@0.1.0` mengalami kegagalan pada Atlassian Cloud karena dua hal: otentikasi mengirim format Bearer token (ditolak HTTP 403) dan memanggil endpoint `/rest/api/2/search` yang sudah dihapus permanen oleh Atlassian (HTTP 410 Gone / CHANGE-2046).
- **Decision**: Mengganti package runner Jira MCP pada [`config/mcp_config.json`](../config/mcp_config.json) menjadi `@aashari/mcp-server-atlassian-jira` yang menggunakan Jira Cloud REST API v3, format output TOON hemat token, dan konfigurasi environment terstandarisasi (`ATLASSIAN_SITE_NAME`, `ATLASSIAN_USER_EMAIL`, `ATLASSIAN_API_TOKEN`).
- **Consequences**: Pemanggilan issue dan pencarian JQL Jira berjalan lancar tanpa error 403/410, didukung pemfilteran respons via JMESPath (`jq`) untuk efisiensi token context window. Kredensial lokal tetap aman di bawah proteksi `git update-index --skip-worktree`.

---

## ADR-012: CLI Multi-Account Switcher (`swagy`) via macOS Keychain dan Token Backups

- **Status**: Deprecated / Superseded by ADR-015
- **Date**: 2026-09-18
- **Source**: Developer request & Codebase implementation (`antigravity-cli/swagy.sh`)
- **Context**: Developer menggunakan dua akun Google (`pakaiwa.id@gmail.com` dan `kaanggara75@gmail.com`) untuk mengakses Antigravity CLI. Sebelumnya, beralih akun memerlukan proses re-autentikasi manual berulang yang menghapus token yang sedang aktif di macOS Keychain.
- **Decision**: Mengembangkan utilitas CLI [`antigravity-cli/swagy.sh`](../antigravity-cli/swagy.sh) berbasis Python 3 yang di-symlink sebagai binary `swagy` di `~/.local/bin/` dan `~/.gemini/antigravity-cli/bin/`. Script menyimpan token per-akun secara lokal pada `~/.gemini/accounts/<email>.token` (permission `600`), melakukan backup otomatis token aktif sebelum switch, merestorasi token akun target ke Keychain entry `gemini / antigravity`, memperbarui `~/.gemini/google_accounts.json`, dan mengosongkan file cache percakapan untuk mencegah tumpang-tindih sesi. Menyediakan alias cepat: `pwa` (`pakaiwa.id@gmail.com`) dan `kaa` (`kaanggara75@gmail.com`).
- **Consequences**: Pergantian akun Google dapat dilakukan instan via terminal (`swagy pwa` atau `swagy kaa`) tanpa re-login manual. File token tersimpan di direktori lokal dengan permission ketat (`700`/`600`) dan terproteksi dari Git tracking. (Catatan: Dihapus dan didepresiasi pada ADR-015 atas permintaan developer).

---

## ADR-013: Konfigurasi Subagent Khusus Java Tech Lead & Architect (`java-dev-lead`)

- **Status**: Accepted
- **Date**: 2026-09-18
- **Source**: Developer request
- **Context**: Tim memerlukan kapabilitas AI khusus yang bertindak sebagai Technical Lead dan Solutions Architect untuk ekosistem Java modern (Java 17/21+, Quarkus, Spring Boot 3.x, Apache Kafka reaktif, Hexagonal/Clean Architecture, dan Domain-Driven Design), mampu merancang arsitektur microservices end-to-end, memastikan zero-allocation hot paths, virtual thread optimization, serta kepatuhan keamanan enterprise.
- **Decision**: Mendefinisikan subagent role [`config/agents/java-dev-lead/agent.md`](../config/agents/java-dev-lead/agent.md) dengan nama `java-dev-lead`. Subagent dibekali toolset lengkap (`run_command`, `view_file`, `write_to_file`, `replace_file_content`, `call_mcp_tool`) dan akses MCP server (`git`, `filesystem`, `context7`, `jira`, `postman`).
- **Consequences**: Desain arsitektur, refactoring berskala besar, integrasi Kafka reaktif, dan scaffolding arsitektur Hexagonal dapat didelegasikan ke subagent `java-dev-lead` secara mandiri tanpa mencemari context window utama.

---

## ADR-014: Penyederhanaan Statusline (5-Hour Quota, Reset Clock, & Penghapusan Scraping Transkrip)

- **Status**: Accepted
- **Date**: 2026-09-30
- **Source**: Developer request & Refactoring [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh)
- **Context**: Statusline sebelumnya menjalankan background subprocess Python untuk men-scrape file `transcript.jsonl` guna mendeteksi pemanggilan aktif MCP dan Skill. Hal ini menimbulkan overhead CPU/disk I/O, file cache sementara di `/tmp/antigravity_skill_mcp_*`, serta tampilan statusline yang terlalu padat bersama alias akun. Developer juga memerlukan visibilitas sisa kuota 5 jam model (`quota["gemini-5h"]` atau `quota["3p-5h"]`) dan jam reset kuota lokal.
- **Decision**: 
  1. Menghapus scraping transkrip aktif MCP/Skill dan alias akun dari [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh).
  2. Mengekstrak persentase 5-hour quota (`QUOTA_PCT`) dan sisa detik reset (`QUOTA_RESET_SEC`), lalu mengonversinya ke waktu jam lokal menggunakan `date -r` dengan format ikon `⏳<pct>% 🕒<HH:MM>`.
  3. Memperbarui [`install.sh`](../install.sh) agar menyinkronkan subdirektori skills ke tiga target sekaligus: `~/.agents/skills/`, `~/.gemini/antigravity-cli/skills/`, dan `~/.gemini/config/skills/`.
- **Consequences**: Statusline menjadi jauh lebih ringan, cepat, tanpa background file scraping transkrip, serta menyajikan informasi kuota dan waktu reset yang bersih dan mudah dibaca langsung dari terminal. Target direktori skills kini kompatibel dengan berbagai skema discovery Antigravity CLI maupun Core.

---

## ADR-015: Penghapusan Utilitas Multi-Account Switcher (`swagy`)

- **Status**: Accepted
- **Date**: 2026-10-12
- **Source**: Developer request
- **Context**: Utilitas CLI switcher akun ganda `swagy.sh` yang memanipulasi token OAuth dan macOS Keychain tidak diperbolehkan dalam kebijakan keamanan dan operasional lingkungan kerja.
- **Decision**: 
  1. Menghapus script [`antigravity-cli/swagy.sh`](../antigravity-cli/swagy.sh) secara permanen dari repositori.
  2. Menghapus symlink dan binary terkait (`swagy`, `agy-switch`, `agy-switch-account`) dari `~/.local/bin/` dan `~/.gemini/antigravity-cli/bin/`.
  3. Memperbarui [`install.sh`](../install.sh) agar tidak lagi memproses maupun menautkan `swagy.sh`.
  4. Memperbarui seluruh dokumentasi arsitektur dan peta codebase untuk mencerminkan penghapusan fitur ini.
- **Consequences**: Tidak ada lagi bypass atau manipulasi token Keychain ganda di level CLI lokal. Manajemen akun Antigravity sepenuhnya mengikuti flow login resmi bawaan client.

---

## ADR-016: Pemisahan Tanggung Jawab Pembuatan PR (`ka-pr`) dan Code Reviewer (`ka-review`)

- **Status**: Accepted
- **Date**: 2026-10-15
- **Source**: Developer request
- **Context**: Sebelumnya, panduan dan aturan review Java (NPE guardrails, thread safety, reactive streaming, memory leaks) tercampur di bagian bawah runbook [`skills/ka-pr/SKILL.md`](../skills/ka-pr/SKILL.md). Hal ini membuat fokus skill pembuatan PR menjadi bias antara otomatisasi API Bitbucket Server dengan tugas pemeriksaan/review kualitas kode.
- **Decision**: 
  1. Memisahkan tanggung jawab secara tegas (*Single Responsibility Principle*).
  2. Mengembalikan [`skills/ka-pr/SKILL.md`](../skills/ka-pr/SKILL.md) murni untuk alur kerja pembuatan Pull Request ke Bitbucket Server On-Premise.
  3. Membuat skill baru terdedikasi [`skills/ka-review/SKILL.md`](../skills/ka-review/SKILL.md) (`ka-review`) khusus sebagai Code Reviewer dan PR Quality Gatekeeper (Java Quarkus/Spring Boot/Kafka dan Go), mencakup NPE prevention, memory leak/OOM elimination, concurrency safety, DRY, dan format laporan review terstruktur dengan actionable diffs.
- **Consequences**: Alur kerja pembuatan PR menjadi bersih dan terfokus pada otentikasi serta REST API Bitbucket. Skill `ka-review` dapat dipanggil secara mandiri kapan saja untuk mereview diff, branch, maupun commit sebelum atau sesudah PR dibuat.

---

## ADR-017: Sentralisasi Konfigurasi RTK dan Integrasi Delegasi AI (gemini-3.5-flash-lite)

- **Status**: Accepted
- **Date**: 2026-11-09
- **Source**: Developer request & RTK integration
- **Context**: File konfigurasi RTK (`config.toml`, `filters.toml`, `pipeline.toml`) sebelumnya berada di direktori sistem lokal `~/Library/Application Support/rtk`, sehingga tidak terlacak oleh version control dotfiles dan berisiko hilang saat setup mesin baru. Selain itu, fitur delegasi task AI (`bulk-read`) membutuhkan model yang ultra-cepat dan tidak mengalami network timeout.
- **Decision**: 
  1. Membuat direktori baru [`rtk/`](../rtk/) di dalam repository yang menyimpan `config.toml`, `filters.toml`, dan `pipeline.toml`.
  2. Menambahkan langkah otomatisasi `[6/7]` pada [`install.sh`](../install.sh) untuk menautkan (symlink) konfigurasi dari repository ke `~/Library/Application Support/rtk/`.
  3. Mengonfigurasi `pipeline.toml` menggunakan model upstream `gemini-3.5-flash-lite` dengan autentikasi berbasis environment variable `GEMINI_API_KEY_RTK` untuk keamanan kredensial dan respon sub-detik (~700ms).
- **Consequences**: Seluruh konfigurasi RTK kini terdokumentasi dan ter-versioning secara terpusat di git, aman dari kebocoran API key, dan memiliki latensi delegasi AI yang cepat dan stabil.

---

## ADR-018: Pelacakan Parsial Konfigurasi Obsidian Vault dan Eksklusi Workspace State

- **Status**: Accepted
- **Date**: 2026-11-09
- **Source**: Developer request & Obsidian setup
- **Context**: File-file konfigurasi Obsidian di `.obsidian/` (seperti visualisasi graph, tema, dan plugin indexing hidden folders) dibutuhkan agar tampilan catatan arsitektur konsisten di seluruh mesin. Namun, file `workspace*.json` selalu berubah setiap kali membuka tab/file sehingga berpotensi mengotori riwayat git commit.
- **Decision**: 
  1. Mengubah aturan [`.gitignore`](../.gitignore) untuk melacak konfigurasi global Obsidian (`app.json`, `appearance.json`, `graph.json`, `community-plugins.json`, dan plugin `hidden-folders-access`).
  2. Mengecualikan secara ketat berkas status lokal `workspace*.json` dari pelacakan git.
- **Consequences**: Setup visualisasi graph Obsidian otomatis terpasang saat repository di-clone tanpa menimbulkan konflik git diff akibat perpindahan kursor atau tab pengguna.

---

## ADR-019: Integrasi Badge Agent Mode dan Pembersihan Output Turn Token pada Statusline Antigravity CLI

- **Status**: Accepted
- **Date**: 2026-11-13
- **Source**: Developer request
- **Context**: Statusline terminal sebelumnya hanya menampilkan status kerja dasar (`● READY`, `⚙ WORKING`, `◆ THINKING`, `🔧 TOOL`) tanpa indikator mode interaksi agent yang sedang aktif (`agentMode` / `cycle_mode`). Selain itu, metrik turn delta token (`turn ↓... ↑...`) di baris kedua dianggap menambah clutter visual.
- **Decision**: 
  1. Memodifikasi [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) untuk membaca field `.agent_mode // .cycle_mode // .mode` dari payload JSON stdin.
  2. Menambahkan fallback pembacaan nilai `"agentMode"` langsung dari `~/.gemini/antigravity-cli/settings.json` jika payload runtime tidak menyertakan key tersebut.
  3. Memformat mode menjadi badge ringkas bersiku di samping indikator status: `[accept]`, `[bypass]`, `[auto]`, `[read]`.
  4. Menghapus tampilan metrik per-turn token delta (`turn ↓... ↑...`) pada baris kedua statusline untuk menjaga estetika ringkas.
- **Consequences**: Developer dapat langsung mengetahui mode persetujuan agent sekilas pandang dari statusline tanpa perlu membuka file konfigurasi, dengan tampilan statusline yang lebih bersih.

---

## ADR-020: Standarisasi Singkatan Model Display Name pada Statusline CLI

- **Status**: Accepted
- **Date**: 2026-11-13
- **Source**: Developer request
- **Context**: Display name model AI dari CLI runtime payload berukuran panjang dan menyertakan level effort thinking (contoh: `"Gemini 3.8 Flash (Low)"`, `"Claude Sonnet 4.6 (Thinking)"`, `"Gemini 4 Carbon (Low)"`, `"GPT-OSS 120B (Medium)"`). Teks panjang ini memakan ruang horizontal statusline pada terminal berukuran kecil atau saat split-pane aktif.
- **Decision**: 
  1. Mengimplementasikan parsing regex bertingkat pada [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) untuk menyingkat display name model:
     - **Gemini 3.x / Flash / Pro**: Format `G<ver><tier_initial>-<effort>` (contoh: `Gemini 3.8 Flash (Low)` $\rightarrow$ `G3.8F-L`).
     - **Gemini 4 Codename**: Format `G4<codename_initial>-<effort>` (contoh: `Gemini 4 Carbon (Low)` $\rightarrow$ `G4C-L`, `Gemini 4 Argon (High)` $\rightarrow$ `G4A-H`, `Gemini 4 Hydrogen (None)` $\rightarrow$ `G4H-N`).
     - **Claude Tier-First**: Format `<Tier> <ver>` tanpa effort thinking (contoh: `Claude Sonnet 4.6 (Thinking)` $\rightarrow$ `Sonet 4.6`, `Claude Opus 4.6 (Thinking)` $\rightarrow$ `Opus 4.6`).
     - **Claude Ver-First**: Format `C<ver>-<tier>-<effort>` (contoh: `Claude 3.5 Sonnet` $\rightarrow$ `C3.5-Sonnet`).
     - **GPT-OSS**: Format `GPT <size>` (contoh: `GPT-OSS 120B (Medium)` $\rightarrow$ `GPT 120B`).
  2. Menghapus suffix `(Thinking)` secara otomatis dari display name model.
- **Consequences**: Nama model pada statusline terminal menjadi ringkas, konsisten, mudah dibaca sekilas pada lebar terminal terbatas, dan tidak memotong badge quota 5 jam.





---

## ADR-021: Penyederhanaan Indikator Penggunaan Konteks pada Statusline CLI

- **Status**: Accepted
- **Date**: 2026-11-13
- **Source**: Developer request
- **Context**: Statusline sebelumnya menampilkan graphical progress bar 10 segmen karakter unicode (`ctx █▒········ 16.2%`). Meskipun visual, komponen graphical bar ini memakan lebar horizontal terminal dan menimbulkan noise visual yang tidak esensial ketika developer hanya membutuhkan angka persentase utilisasi context window yang tepat.
- **Decision**: 
  1. Menghapus komputasi perulangan segmen graphical bar unicode (`█`, `▓`, `▒`, `░`, `·`) pada [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh).
  2. Mengganti format tampilan menjadi teks minimalis `ctx: <PCT>%` (contoh: `ctx: 16.2% (32.4k/200.0k)`).
  3. Mempertahankan pewarnaan dinamis berbasis ambang batas persentase (hijau `< 60%`, kuning `60-84%`, merah `≥ 85%`) langsung pada teks angka persentase.
- **Consequences**: Statusline menjadi lebih ramping, menghemat ruang horizontal terminal, mengurangi overhead pemrosesan string perulangan bash, dan tetap mempertahankan sinyal peringatan visual lewat warna angka.

---

## ADR-022: Indikator Status Git Dinamis Berbasis Simbol State dan Pewarnaan Statusline

- **Status**: Accepted
- **Date**: 2026-11-14
- **Source**: Developer request
- **Context**: Status Git di baris statusline terminal sebelumnya hanya menggunakan simbol statis ` <branch>` dengan warna kuning saat dirty dan hijau saat clean, tanpa informasi apakah commit lokal sudah di-push (*ahead*), perlu pull (*behind*), atau diverged dari remote. Selain itu, formatting sebelumnya sempat menempelkan angka delta commit langsung ke nama branch (misal: `main17*`), yang membingungkan identitas nama branch.
- **Decision**: 
  1. Menggunakan parser `git status --porcelain=v2 --branch` pada [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) untuk mendeteksi `branch.head`, `branch.ab` (`+ahead -behind`), dan status dirty secara atomik dan efisien.
  2. Mengimplementasikan pemetaan simbol status dinamis:
     - `✓ <branch>` : Status *clean* dan sinkron penuh dengan remote branch.
     - `* <branch>` : Terdapat perubahan lokal yang belum di-commit (*dirty*).
     - `⇡ <branch> [+N]` : Terdapat $N$ commit lokal yang belum di-push ke remote (*ahead*).
     - `⇣ <branch> [-N]` : Remote memiliki $N$ commit baru yang belum di-pull (*behind*).
     - `⇅ <branch> +N-M` : Kondisi *diverged* (kombinasi ahead dan behind).
  3. Memisahkan angka kuantitas commit dan penanda dirty dengan spasi yang jelas (contoh: `⇡ main +17 *` alih-alih `main17*`).
  4. Pewarnaan teks branch: Hijau terang (`FG_BRIGHT_GREEN`) jika bersih/clean, dan Kuning terang (`FG_BRIGHT_YELLOW`) jika terdapat perubahan dirty.
- **Consequences**: Developer dapat langsung mengetahui status sinkronisasi Git secara instan sekilas pandang dari statusline tanpa perlu menjalankan `git status` secara manual.


---

## ADR-023: Layout Split Rata Kiri-Kanan Statusline CLI dengan Kalkulasi Lebar Emoji

- **Status**: Accepted
- **Date**: 2026-11-26
- **Source**: Developer request (`git show 8335b9b`)
- **Context**: Pada lebar terminal lebar (`COLS >= 120`), seluruh metrik statusline sebelumnya dicetak berderet ke kiri, sementara sisi kanan yang berisi emoji full-width (seperti `🛡️`, `⏳`, `🕒`, `📦`, `🤖`, `⚡`) berisiko terpotong di batas kanan terminal (`🛡️ of` alih-alih `🛡️ off`) akibat ketidakakuratan panjang karakter UTF-8 vs kolom visual terminal.
- **Decision**: 
  1. Memisahkan elemen statusline pada mode lebar (`COLS >= 120`) di [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) menjadi `LEFT_SIDE` (state, mode badge, title, model, git) dan `RIGHT_SIDE` (5h quota & reset clock, context usage, counts, sandbox).
  2. Menambahkan helper `calc_pad` berbasis `python3` (`unicodedata.east_asian_width` + pengecekan range Unicode emoji `0x1F000-0x1FAFF`, `0x2300-0x27BF`, `0x2B00-0x2BFF` serta pengabaian variation selector `\ufe0f`) dengan margin proteksi 1 kolom (`cols - lw - rw - 1`).
  3. Menyeragamkan separator sisi kiri menjadi `|` dan menambahkan jeda baris bawah (`\n\n`).
- **Consequences**: Bagian kuota dan context menempel rapi rata kanan pada terminal lebar tanpa terpotong di tepi layar, dengan konsekuensi tambahan ketergantungan ringan ke `python3` saat `COLS >= 120` (dengan fallback padding `2` jika gagal).

---

## ADR-024: Dukungan Effort Level `XHigh` (`-XH`) pada Model Shortener Statusline

- **Status**: Accepted
- **Date**: 2026-11-26
- **Source**: Developer request
- **Context**: Model baru dengan level effort ekstra tinggi seperti `"Gemini 4 Hydrogen (XHigh)"` tidak tercakup oleh pola regex effort sebelumnya (`Low`, `Medium`, `High`, `None`, `Thinking`), sehingga statusline hanya menampilkan singkatan dasar `G4H` tanpa indikator effort `-XH`.
- **Decision**: 
  1. Menambahkan cabang regex case-insensitive `\([Xx]-?[Hh][Ii][Gg][Hh]\)` pada [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) untuk memetakan effort ke `-XH`.
  2. Memperbarui pola pembersihan `sed -E` pada `base` untuk ikut menghapus `(XHigh)` / `(X-High)`.
- **Consequences**: Model dengan effort `XHigh` kini dirender konsisten (contoh: `Gemini 4 Hydrogen (XHigh)` $\rightarrow$ `G4H-XH`, `Gemini 3.8 Flash (XHigh)` $\rightarrow$ `G3.8F-XH`).


---

## ADR-025: Penegasan Batasan Workspace dan Transparansi Perubahan File

- **Status**: Accepted
- **Date**: 2026-11-30
- **Source**: Developer instruction
- **Context**: Terdapat kebutuhan keamanan operasional agar agent AI tidak melakukan perubahan, penambahan, atau penghapusan file konfigurasi secara diam-diam (*silent modification*) tanpa sepengetahuan developer, khususnya file di luar direktori project/workspace aktif (seperti di `$HOME`, `~/.config/`, dotfiles sistem lain, atau repositori terpisah).
- **Decision**: 
  1. Menambahkan aturan eksplisit **Workspace Boundary & Transparency** pada [`AGENTS.md`](../AGENTS.md) dan [`GEMINI.md`](../GEMINI.md).
  2. Mewajibkan agent memberikan penjelasan dampak dan alasan yang transparan serta meminta konfirmasi/review eksplisit sebelum menyentuh atau memodifikasi file di luar workspace saat ini.
- **Consequences**: Seluruh interaksi agent menjadi transparan, mencegah modifikasi file sistem yang tidak diinginkan di luar batas proyek, dan memastikan developer memegang kontrol penuh atas perubahan file.

---

## ADR-026: Penggabungan `ifg-review` ke dalam `ka-review` (`v2.0.0`)

- **Status**: Accepted
- **Date**: 2026-12-13
- **Source**: Developer request & Codebase evidence ([`skills/ka-review/SKILL.md`](../skills/ka-review/SKILL.md))
- **Context**: Terdapat kebutuhan untuk menyatukan pendekatan review pragmatis multi-target/multi-platform (`ifg-review`) dengan audit mendalam khusus Java (Quarkus/Spring Boot/Kafka/REST Client) dan Go (`ka-review`) tanpa memelihara dua skill terpisah.
- **Decision**: Menggabungkan fitur *safety boundary* (untrusted data & verification rules), multi-target URL parsing (Bitbucket local fetch + REST API fallback, GitLab, GitHub), `[CROSS-PR INTEGRATION]`, dan token-aware context gathering ke dalam [`skills/ka-review/SKILL.md`](../skills/ka-review/SKILL.md) (`v2.0.0`).
- **Consequences**: `ka-review` menjadi satu-satunya skill review kode yang terstandarisasi dan terlacak di repositori, dengan cakupan lintas platform serta tetap menjaga kedalaman audit teknis Java & Go.

---

## ADR-027: Kewajiban Penggunaan Tool `ask_question` untuk Konfirmasi Interaktif

- **Status**: Accepted
- **Date**: 2026-12-16
- **Source**: Developer request & Workspace guidelines ([`AGENTS.md`](../AGENTS.md), [`GEMINI.md`](../GEMINI.md))
- **Context**: Agent sebelumnya hanya menuliskan opsi `(Yes / No / write in)` sebagai teks biasa saat meminta konfirmasi, sehingga UI radio button tidak muncul bagi user.
- **Decision**: Menambahkan *Interactive Confirmation Rule* pada [`AGENTS.md`](../AGENTS.md) dan [`GEMINI.md`](../GEMINI.md) yang mewajibkan agent memanggil tool `ask_question` dengan opsi jawaban jelas (misalnya `Yes` dan `No`) untuk setiap pertanyaan *yes/no* atau konfirmasi pilihan.
- **Consequences**: User selalu mendapatkan UI pilihan interaktif (radio button + opsi `Other` / *write in*) untuk setiap konfirmasi dari agent.

---

## ADR-028: Penambahan Mapping State `reviewing` dan `authenticating` pada Statusline & Title CLI

- **Status**: Accepted
- **Date**: 2026-12-17
- **Source**: Empirical CLI log inspection (`/tmp/statusline_states.log`) & Codebase evidence ([`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh), [`antigravity-cli/title.sh`](../antigravity-cli/title.sh))
- **Context**: Pengujian langsung terhadap JSON `agent_state` yang dikirim oleh Antigravity CLI mengonfirmasi adanya state `reviewing` dan `authenticating` yang sebelumnya jatuh ke fallback `*`.
- **Decision**: Menambahkan mapping eksplisit untuk `reviewing` (`🔍 REVIEWING` / `🔍`) dan `authenticating` (`🔐 AUTH` / `🔐`) pada [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh) dan [`antigravity-cli/title.sh`](../antigravity-cli/title.sh).
- **Consequences**: Indikator status terminal dan tmux pane menjadi lebih informatif dan akurat saat sesi sedang dalam tahap autentikasi maupun review.
