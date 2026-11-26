# Project TODO & Technical Debt

Dokumen ini menginventarisasi technical debt, peluang peningkatan arsitektur, dan item pekerjaan yang perlu diperhatikan di repositori `.gemini`.

---

## 1. Immediate Tasks
_Peningkatan atau perbaikan yang relevan dengan stabilitas dan konsistensi sistem saat ini._
- [ ] [`antigravity-cli/statusline.sh`](../antigravity-cli/statusline.sh): Perbarui variabel hardcoded `REPO_SETTINGS="/Users/i/work/KAnggara75/.gemini/antigravity-cli/settings.json"` (baris 146) agar dinamis mengikuti lokasi repositori aktif saat ini (`/Users/i/work/ka/KAnggara75/.gemini`).
- [ ] [`.gitignore`](../.gitignore) & [`antigravity-cli/settings.json`](../antigravity-cli/settings.json): Pertimbangkan menambahkan `state.json` dan [`trustedFolders.json`](../trustedFolders.json) ke `.gitignore`, serta mengevaluasi pembersihan entri `mcp(...)` database internal pada `antigravity-cli/settings.json` (baris 83–94) jika repositori dipublikasikan.
- [ ] [`install.sh`](../install.sh): Uji perilaku instalasi pada mesin baru jika direktori `~/.gemini/` belum ada sama sekali untuk memastikan pembuatan parent direktori berjalan mulus.

---

## 2. Existing Code Annotations (TODO / FIXME)
_Catatan perbaikan atau peringatan teknis dari source code:_
- Tidak ditemukan marker `TODO` atau `FIXME` yang belum diselesaikan pada source code shell scripts dan python scripts repositori ini (kode dalam status clean).

---

## 3. Technical Debt & Structural Improvements
_Pekerjaan arsitektural jangka panjang untuk meningkatkan keandalan dan fleksibilitas dotfile:_
- [ ] **Cross-Platform Compatibility**: Saat ini pemutaran audio di hooks dan statusline mengandalkan `afplay` bawaan macOS. Jika di kemudian hari digunakan di Linux, perlu ditambahkan fallback (misalnya `aplay` atau `paplay`).
- [ ] **Automated Linting**: Pertimbangkan untuk menambahkan script linting bash (`shellcheck`) ke dalam pipeline lokal atau skill untuk memvalidasi script shell secara otomatis sebelum commit.
