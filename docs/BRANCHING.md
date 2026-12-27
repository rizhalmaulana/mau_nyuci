# Branching, Layering & Aturan Commit/Push

Dokumen ini adalah aturan operasional Git untuk monorepo MauNyuci. **Wajib
dibaca setiap agent/developer sebelum melakukan commit, push, release, atau
patch otomatis.**

Terkait: `AGENTS.md`, `docs/VERSIONING.md`, `docs/SHOREBIRD_CI.md`.

---

## 1. Prinsip dasar monorepo

Repo `mau_nyuci` berisi **satu repository** untuk:

| Path | Isi | Dampak perubahan |
|---|---|---|
| `maunyuci_core/` | Library bersama | **Ketiga app** (customer, store, driver) |
| `maunyuci_customer/` | App customer | Hanya customer |
| `maunyuci_store/` | App store | Hanya store |
| `maunyuci_driver/` | App driver | Hanya driver |
| `dart_defines/`, `docs/`, `.github/` | Konfigurasi, dokumen, CI | Tidak langsung ke AAB, tetapi memengaruhi rilis/CI |

Branch di Git adalah snapshot **seluruh repo**, bukan per app. Isolasi rilis
tidak berasal dari banyak branch, melainkan dari:

1. `pubspec.yaml` masing-masing app (`version: X.Y.Z+BUILD` independen).
2. Tag annotated berprefix app: `<app>-vX.Y.Z+BUILD`.
3. `shorebird.yaml` (`app_id` berbeda per app).
4. Disiplin memilih commit/tag sumber build dan tidak mencampur perubahan core
   yang belum direncanakan.

---

## 2. Model branch

Gunakan **trunk-based sederhana**:

```text
main (stabil, default branch, dilindungi)
 ├── feat/<scope>        # fitur, umur pendek, PR ke main
 ├── fix/<scope>         # perbaikan biasa, umur pendek, PR ke main
 ├── docs/<scope>        # dokumentasi, umur pendek, PR ke main
 └── hotfix/<app>        # patch produksi, dibuat dari TAG release app
```

### 2.1 `main`

- Satu-satunya branch jangka panjang.
- Harus selalu stabil dan releasable.
- **Dilarang push langsung** untuk perubahan kode; gunakan Pull Request.
- **Dilarang force push dan penghapusan branch.**

### 2.2 Branch kerja (`feat/`, `fix/`, `docs/`, `chore/`)

- Dibuat dari `main` terbaru.
- Umur pendek; hapus setelah PR di-merge.
- Nama sebaiknya menyebut app/scope, mis.:
  - `feat/store-promo`
  - `fix/customer-checkout`
  - `fix/core-refresh-token`
  - `docs/branching-guide`
- Satu branch fokus pada satu tujuan. Jangan mencampur perubahan customer dan
  store dalam satu branch kecuali memang perubahan lintas app/core yang
  direncanakan.

### 2.3 Branch hotfix (`hotfix/<app>`)

- Dibuat **dari tag release app yang akan dipatch**, bukan dari `main`:
  ```powershell
  git fetch --tags
  git switch -c hotfix/store store-v1.0.0+1
  ```
- Hanya untuk perbaikan **Dart-only** yang kompatibel dengan release tersebut.
- **Tidak boleh mengubah `version:` di `pubspec.yaml`.**
- Patch dijalankan lewat workflow manual dengan `ref: hotfix/<app>` dan
  `release_version` sesuai tag.
- Setelah patch terverifikasi dan di-rollout, perbaikan wajib di-merge atau
  di-cherry-pick ke `main` agar tidak hilang di rilis berikutnya.
- Jika perbaikan juga menyentuh `maunyuci_core`, cherry-pick hanya perubahan
  core yang diperlukan; jangan membawa perubahan core lain yang belum dirilis.
- Satu branch hotfix per app/per release. Jangan memakai satu branch hotfix
  untuk customer, store, dan driver sekaligus.

### 2.4 Branch lama

Branch berikut adalah warisan pengembangan sebelumnya dan **bukan pola untuk
pekerjaan baru**:

- `version/1.0.0`
- `feature/customer-menu`
- `feature/store-menu`

`version/1.0.0` sudah dipakai untuk rilis pertama; setelah PR ke `main`
di-merge, branch tersebut boleh dihapus. Branch `feature/*` lama boleh dihapus
setelah dipastikan tidak ada pekerjaan yang belum di-merge. Jangan membuat
branch `version/*` baru untuk pengembangan rutin.

---

## 3. Matriks skenario perubahan

| Perubahan | Branch | CI | Rilis/patch |
|---|---|---|---|
| UI/logic customer saja | `feat/customer-...` atau `fix/customer-...` dari `main` | Analyze/test customer | Release penuh customer jika perlu versi baru |
| UI/logic store saja | `feat/store-...` atau `fix/store-...` dari `main` | Analyze/test store | Release penuh store |
| UI/logic driver saja | `feat/driver-...` atau `fix/driver-...` dari `main` | Analyze/test driver | Release penuh driver |
| Dart-only `maunyuci_core`, kompatibel | `fix/core-...` dari `main` | **CI Core wajib hijau** | Patch semua app terdampak ke release masing-masing |
| Perubahan perilaku/kontrak core | `fix/core-...` atau `feat/core-...` dari `main` | CI Core + analyze ketiga app | Release penuh ketiga app |
| Plugin/native/manifest/Gradle/Firebase/Flutter SDK | Branch dari `main` | CI terkait | **Release penuh**, tidak bisa patch |
| Dokumentasi/CI saja | `docs/...` dari `main` | Sesuai workflow | Tidak perlu release |
| Bug Dart-only pada release yang sudah berjalan | `hotfix/<app>` dari tag release app | Analyze app terkait | Patch Shorebird dari branch hotfix |

---

## 4. Tag, versi, dan rilis

- Format versi: `MAJOR.MINOR.PATCH+BUILD` per app.
- Tag annotated: `<app>-vX.Y.Z+BUILD`, mis. `store-v1.0.0+1`.
- Tag **hanya** dibuat di commit yang dipakai untuk release.
- **Jangan pernah memindahkan, menimpa, atau menghapus tag release** yang sudah
  di-push. Jika rilis salah, naikkan `BUILD` dan buat rilis/tag baru.
- Tag dibuat dan di-push hanya saat diminta user atau bagian dari prosedur
  release yang disetujui; agent tidak boleh membuat/menghapus tag otomatis
  tanpa instruksi.
- Argumen rilis dan patch wajib sama:
  - `--flutter-version=3.32.7`
  - `--dart-define-from-file=../dart_defines/prod.json` (relatif folder app)
- Build release harus lewat `shorebird release`, bukan `flutter build` biasa.
- Untuk build yang benar-benar terisolasi dari commit lain, gunakan worktree
  dari tag:
  ```powershell
  git worktree add C:\tmp\release-store store-v1.0.0+1
  ```

---

## 5. Layering kode (wajib sebelum commit)

### 5.1 Alur data

```text
View → Controller (GetX) → Repository → Provider → ApiClientNetwork → API
```

- **Jangan lompati layer.**
- `View` hanya menampilkan state dan memanggil aksi Controller; tidak boleh
  memanggil Provider/API/Dio langsung.
- `Controller` mengatur state dan memanggil `Repository`; tidak boleh memakai
  Dio/HTTP langsung.
- `Repository` memanggil `Provider`, menormalisasi error, dan memetakan model;
  tidak berisi widget/UI.
- `Provider` memakai `ApiClientNetwork` dan endpoint dari `ApiConstants`; tidak
  berisi UI atau logika navigasi.
- `ApiClientNetwork`/`ApiClient` adalah satu-satunya jalur HTTP. Jangan memakai
  `Dio` langsung atau `ApiClient.formDataClient` yang sudah deprecated.

### 5.2 Penempatan file berdasarkan layer

| Jenis perubahan | Lokasi wajib |
|---|---|
| Endpoint/path API | `maunyuci_core/lib/constants/api_constants.dart` |
| State + orkestrasi fitur | `<app>/lib/app/modules/<fitur>/controllers/` |
| UI layar | `<app>/lib/app/modules/<fitur>/views/` |
| Binding DI GetX | `<app>/lib/app/modules/<fitur>/bindings/` |
| HTTP provider | `<app>/lib/app/data/providers/` |
| Repository app | `<app>/lib/app/data/repositories/` |
| Model app | `<app>/lib/app/data/models/` (subfolder bila perlu) |
| Route & halaman | `app/routes/app_routes.dart` **dan** `app_pages.dart` + binding; pakai konstanta `Routes.*` |
| Widget/theme/helper dipakai >1 app | `maunyuci_core/lib/` |
| Shim kompatibilitas di app | Hanya `export`, **jangan** menambah implementasi baru |
| Auth/session | `SecureStorageHelper` + interceptor core; jangan simpan token plain text |
| Realtime | `SignalRClient`; selalu `off` listener saat dispose |
| Notifikasi | `NotificationService`; callback via `onNotificationTap`/`onFcmTokenRefresh` |

### 5.3 Aturan layering lintas app

- **Shared code wajib ke `maunyuci_core`**, bukan copy-paste ke app lain.
- `custom_shimmer` tetap app-specific (komposisi skeleton per layar).
- Perubahan di `maunyuci_core` dianggap **berdampak ke ketiga app**. Jelaskan
  dampaknya di PR/commit dan jalankan `CI Core` + test core.
- Jangan menambah backend/server/migration di repo ini.
- Teks UI/komentar berbahasa Indonesia; identifier kode berbahasa Inggris.
- Ukuran UI memakai helper `R` (`R.w`, `R.h`, `R.sp`, `R.r`).
- Jangan mengubah verifikasi TLS atau mengaktifkan cleartext di luar build debug.

---

## 6. Checklist wajib sebelum commit/push (agent & developer)

### A. Baca konteks

- [ ] Sudah membaca `AGENTS.md`.
- [ ] Sudah membaca `docs/BRANCHING.md` (dokumen ini).
- [ ] Sudah membaca `docs/VERSIONING.md` dan/atau `docs/SHOREBIRD_CI.md` bila
      menyentuh rilis, patch, atau workflow.
- [ ] Sudah memeriksa `git status --short` dan diff; tidak menimpa perubahan
      user yang belum di-commit tanpa membaca diff-nya.

### B. Branch & scope

- [ ] Sedang berada di branch yang benar (bukan `main` untuk perubahan kode;
      hotfix harus dari tag release app).
- [ ] Branch dibuat dari basis yang benar (`main` untuk fitur/fix, tag release
      untuk hotfix).
- [ ] Perubahan hanya menyentuh file yang relevan dengan tujuan branch.
- [ ] Jika mengubah `maunyuci_core`, dampak ke ketiga app sudah
      dipertimbangkan dan diuji.
- [ ] Tidak mengubah `version:` pubspec saat membuat patch/hotfix.

### C. Layering

- [ ] Alur `View → Controller → Repository → Provider → ApiClientNetwork → API`
      dipatuhi; tidak ada layer yang dilompati.
- [ ] Tidak ada Dio/HTTP langsung di Controller/View/Provider.
- [ ] Endpoint baru ada di `ApiConstants` (tidak hardcode).
- [ ] Shared widget/theme/helper masuk `maunyuci_core`, bukan duplikasi.
- [ ] Model di `data/models/` (bukan `data/model/`); route terdaftar di
      `app_routes.dart` + `app_pages.dart` + binding.
- [ ] Tidak ada perubahan keamanan yang dilarang (TLS bypass, cleartext release,
      token plain text).

### D. Rahasia & file terlarang

- [ ] `git diff --cached --name-only` diperiksa sebelum commit.
- [ ] Tidak ada `android/key.properties`, `*.jks`, `*.keystore`,
      `local.properties`, token/API key, atau file `.env` yang ter-stage.
- [ ] Keystore produksi tetap di luar repo dan hanya di GitHub Secrets.

### E. Verifikasi

- [ ] Jika dependency berubah: `flutter pub get` core dulu, lalu app terkait.
- [ ] `flutter analyze --no-pub` bersih untuk package yang diubah.
- [ ] Test dijalankan untuk package yang diubah (core: `flutter test --no-pub`
      di `maunyuci_core`; store: test yang tersedia).
- [ ] Untuk perubahan workflow: YAML valid dan nama secret sesuai
      `docs/SHOREBIRD_CI.md`.
- [ ] Untuk hotfix: `release_version` sama dengan `version:` pubspec dan tag
      sumber.

### F. Commit & push

- [ ] Commit atomik dengan pesan jelas (contoh: `fix(store): ...`,
      `feat(customer): ...`, `docs: ...`).
- [ ] Jangan `--amend` atau force-push branch yang sudah dibagikan tanpa izin.
- [ ] Push hanya ke branch kerja saat ini, bukan langsung ke `main`.
- [ ] Buat PR ke `main` (atau biarkan user yang membuat PR bila tidak diminta).
- [ ] Jangan push tag/release/patch ke produksi otomatis tanpa instruksi
      eksplisit user.
- [ ] Setelah push, verifikasi `git status -sb` dan bandingkan `HEAD` dengan
      `origin/<branch>`.

---

## 7. Guardrail GitHub yang disarankan

1. **Branch protection `main`:**
   - Require pull request before merging.
   - Require status check `CI Core` (dan CI app terkait bila nanti tersedia).
   - Dismiss stale approvals bila ada review.
   - Disallow force pushes dan deletions.
2. **Tag protection / kebijakan tag:** batasi pembuatan/penghapusan tag release;
   tag yang sudah di-push tidak boleh dipindah.
3. **Environment `production-shorebird`:** required reviewer untuk patch
   produksi (opsional tetapi disarankan).
4. **Secrets:** hanya di GitHub Secrets; jangan pernah muncul di diff, log, atau
   pesan commit.
5. **CI tambahan yang disarankan:** workflow analyze/test per app dengan path
   filter `maunyuci_<app>/**` dan `maunyuci_core/**`.

---

## 8. Perintah cepat

```powershell
# Fitur/fix biasa dari main
git switch main
git pull origin main
git switch -c feat/store-promo

# Hotfix dari tag release app
git fetch --tags
git switch -c hotfix/store store-v1.0.0+1

# Cek sebelum commit
git status --short
git diff
git add <file-yang-relevan-saja>
git diff --cached --name-only

# Push branch kerja (bukan main)
git push -u origin feat/store-promo

# PR ke main dibuka di GitHub, bukan push langsung ke main
```

Jika ada aturan di dokumen ini yang bertentangan dengan instruksi user pada
suatu tugas, **tanyakan dulu ke user sebelum merge/push**, terutama untuk
force-push, perubahan `main`, tag release, atau rilis/patch produksi.
