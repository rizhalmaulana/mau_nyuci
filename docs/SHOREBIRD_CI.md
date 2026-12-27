# CI/CD Shorebird (GitHub Actions)

Status: **fase 1 diimplementasikan dan sudah di-push** — file workflow ada di
`.github/workflows/`, `ci-core.yml` sudah berjalan sukses di GitHub, secrets
GitHub + keystore produksi sudah tersedia, dan ketiga app sudah punya release
Shorebird pertama: Customer, Store, dan Driver `1.0.0+1` (aktif, dengan tag
`{customer,store,driver}-v1.0.0+1`). Patch manual siap diuji.

Terkait: `docs/VERSIONING.md`.

## 1. Tujuan & non-goal

Tujuan:
- Silent update (patch) per app: customer, store, driver.
- Setiap app dapat di-patch independen sesuai versi release-nya.
- Perubahan `maunyuci_core` tetap terdeteksi dan tidak merusak rilis app.

Non-goal:
- Backend/deployment server.
- Rilis iOS otomatis (ditunda; butuh runner macOS dan signing Apple).
- Auto-patch setiap push ke `main` (sengaja dihindari, lihat §4).

## 2. Topologi

| Unit | Jenis | Shorebird app? | Catatan |
|---|---|---|---|
| `maunyuci_core` | Library (path dependency) | **Tidak** | Ikut terkompilasi ke ketiga app |
| `maunyuci_customer` | App | Ya (`2872a65a-…`) | Punya `shorebird.yaml` |
| `maunyuci_store` | App | Ya (`0c72f498-…`) | Punya `shorebird.yaml` |
| `maunyuci_driver` | App | Ya (`9db335c0-…`) | Punya `shorebird.yaml` |

`maunyuci_core` tidak butuh `shorebird.yaml`, release, atau patch workflow.
Perubahan core berdampak ke tiga app sekaligus (lihat §9).

## 3. Inventaris workflow

| File | Trigger | Isi | Status |
|---|---|---|---|
| `ci-core.yml` | PR/push yang menyentuh `maunyuci_core/**` | `flutter analyze` + `flutter test` core | **Ada** |
| `_shorebird-patch.yml` | `workflow_call` | Patch Android reusable + validasi versi + guard signing | **Ada** |
| `patch-customer.yml` | `workflow_dispatch` | Caller customer | **Ada** |
| `patch-store.yml` | `workflow_dispatch` | Caller store | **Ada** |
| `patch-driver.yml` | `workflow_dispatch` | Caller driver | **Ada** |
| `_shorebird-release.yml` | `workflow_call` | Release penuh Android | Belum (fase berikutnya) |
| `release-{app}.yml` | `workflow_dispatch` / tag | Caller release | Belum (fase berikutnya) |

Fase 1 hanya patch manual. Fase 2 dapat menambah trigger branch hotfix dan
release penuh.

## 4. Kebijakan trigger

### Fase 1 (sudah diimplementasikan): manual dispatch

Input pada `patch-{app}.yml`:
- `release_version` — wajib eksplisit (mis. `1.0.0+1`), bukan default
  `latest` untuk production.
- `ref` — branch/tag sumber patch, default `hotfix/{customer,store,driver}`.
- `track` — opsional di reusable workflow, default `stable`.

### Fase 2 (belum dibuat): hotfix branch

Rencana branch:

```
hotfix/customer
hotfix/store
hotfix/driver
```

Patch otomatis hanya dari branch ini, bukan `main`. Branch hotfix dibuat dari
tag release yang akan dipatch. Branch dan trigger otomatisnya belum dibuat.

### Mengapa bukan `main`?

`shorebird patch` membangun kode dari checkout saat ini dan mencocokkannya ke
release. Jika `main` sudah berisi fitur yang belum dirilis, patch bisa mengirim
kode yang belum dites ke user. Patch harus berasal dari lineage release yang
jelas (tag → branch hotfix).

### Konkurensi

Caller memakai `concurrency` per app, yaitu `group: shorebird-patch-<app>`
dengan `cancel-in-progress: false`, agar patch yang sedang berjalan tidak
dibatalkan.

## 5. Secrets & autentikasi

| Secret | Isi |
|---|---|
| `SHOREBIRD_TOKEN` | API key service account Shorebird (`GitHub Actions`) |
| `ANDROID_KEYSTORE_BASE64` | File `.jks` produksi, base64 |
| `ANDROID_STORE_PASSWORD` | Password keystore |
| `ANDROID_KEY_PASSWORD` | Password key |
| `ANDROID_KEY_ALIAS` | Alias key |

Langkah persiapan (sudah selesai):
1. Service account Shorebird `GitHub Actions` (role Developer) + API key
   tersimpan sebagai `SHOREBIRD_TOKEN` (satu token untuk ketiga app).
2. Keempat secret Android signing terisi (satu keystore produksi untuk ketiga
   app): `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
   `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS` (`upload`).
3. `shorebird login:ci` **tidak dipakai** lagi (deprecated per 1 Okt 2026).
4. Opsional: environment `production-shorebird` di GitHub dengan required
   reviewer untuk patch production.

## 6. Android signing di CI

`shorebird patch android` menjalankan `flutter build`, jadi keystore wajib ada.

- Workflow men-decode `ANDROID_KEYSTORE_BASE64` ke `$RUNNER_TEMP/upload.jks`
  (di luar checkout).
- Workflow menulis `<app>/android/key.properties` dengan `storeFile` absolut ke
  path tersebut, lalu gagal jika file itu tidak berhasil dibuat.
- Konfigurasi Gradle membaca `android/key.properties` (lihat README).
- Keystore produksi (`upload-keystore.jks`, alias `upload`) disimpan di luar
  repo dan tersedia sebagai GitHub Secrets; repo tetap hanya menyimpan
  `android/key.properties.example` di tiap app.
- Tanpa `key.properties`, build release lokal akan memakai debug signing
  (fallback). Jangan gunakan fallback itu untuk distribusi.

## 7. Flutter & argumen build

- Pin Flutter release: **3.32.7** (versi project, tersedia di daftar versi
  Shorebird). CLI Shorebird 1.6.138 defaultnya 3.47.9, jadi flag eksplisit
  diperlukan saat release.
- Patch otomatis memakai Flutter dari release terkait.
- Release dan patch wajib memakai argumen defines yang sama:
  `--dart-define-from-file=../dart_defines/prod.json` (relatif terhadap folder
  app).
- Contoh perintah dari folder app:

```bash
shorebird release android \
  --flutter-version=3.32.7 \
  --dart-define-from-file=../dart_defines/prod.json

shorebird patch android \
  --dart-define-from-file=../dart_defines/prod.json
```

- Saat flavor/target ditambahkan nanti, keduanya juga harus sama antara release
  dan patch.
- Jangan mencampur release tanpa defines dengan patch ber-defines (Shorebird
  1.6.138+ memeriksa kecocokan ini).

## 8. Versi

- Versi tiap app independen: `MAJOR.MINOR.PATCH+BUILD` (lihat
  `docs/VERSIONING.md`).
- Ketiga app saat ini memakai `version: 1.0.0+1` eksplisit.
- Patch **tidak mengubah** `version:` di pubspec.
- `_shorebird-patch.yml` memvalidasi bahwa versi di `pubspec.yaml` sama dengan
  `release_version` yang dimasukkan (pubspec tanpa `+BUILD` dinormalkan `+1`).
- `BUILD` naik hanya untuk release penuh.

## 9. Dampak perubahan `maunyuci_core`

| Perubahan core | Tindakan |
|---|---|
| Dart-only, kompatibel | Patch ketiga app ke release masing-masing |
| Dart-only, tapi butuh perilaku baru | Release penuh ketiga app (versi masing-masing) |
| Dependency/plugin/native/manifest | Release penuh ketiga app |
| Internal, tanpa perubahan perilaku | CI core cukup; patch opsional |

Tidak ada workflow Shorebird core. Koordinasi dilakukan dengan menjalankan
tiga caller patch/release setelah CI core hijau.

## 10. iOS

Ditunda. Belum ada workflow iOS, dan `GoogleService-Info.plist` belum ada di
ketiga app. Nanti butuh:
- Runner `macos-*` dengan versi Xcode yang dipinkan.
- Sertifikat distribusi + provisioning profile sebagai secrets.
- `ExportOptions.plist`.
- Xcode dan runner yang sama antara release dan patch.

## 11. Rollout & verifikasi

1. Patch dijalankan → catat `patch-number` (output action).
2. `shorebird preview` untuk menguji sebelum rollout.
3. Rollout ke track/bertahap bila didukung.
4. Pantau crash/analytics; siapkan rollback dengan release berikutnya
   (Shorebird tidak "membatalkan" patch yang sudah terpasang).

## 12. Guardrail

- [x] Workflow patch reusable + tiga caller tersedia.
- [x] Validasi `version` pubspec sama dengan `release_version`.
- [x] Guard `key.properties` gagal keras jika tidak berhasil dibuat.
- [x] Perubahan di-commit dan di-push ke GitHub.
- [x] `ci-core.yml` sudah berjalan sukses di GitHub.
- [x] Service account + `SHOREBIRD_TOKEN` tersedia.
- [x] Keystore produksi + empat secret signing tersedia.
- [ ] Patch hanya dari tag release atau branch hotfix yang diturunkan dari tag.
- [ ] Defines/target/flavor sama dengan release.
- [ ] Tidak ada perubahan native di patch (Shorebird akan menolak; jangan
      dipaksa).
- [ ] Environment protection untuk patch production.
- [ ] Simpan `patch-number` di catatan rilis.
- [x] Release Shorebird pertama berhasil untuk ketiga app (`1.0.0+1`, tag
      `customer-v1.0.0+1`, `store-v1.0.0+1`, `driver-v1.0.0+1`).

## 13. File workflow aktual

Sumber kebenaran ada di `.github/workflows/` (bukan duplikat di dokumen ini):

- `ci-core.yml` — checkout, Flutter 3.32.7, `pub get`, `analyze`, `test` untuk
  `maunyuci_core`.
- `_shorebird-patch.yml` — checkout `ref`, validasi versi pubspec, setup
  Shorebird + Java 17, decode keystore dan tulis `key.properties`, jalankan
  `shorebirdtech/shorebird-patch@v1` dengan platform Android, track, defines
  production, lalu menulis nomor patch ke ringkasan job.
- `patch-customer.yml`, `patch-store.yml`, `patch-driver.yml` — caller manual
  yang meneruskan `working_directory`, `release_version`, dan `ref` ke
  reusable workflow dengan `secrets: inherit`.

## 14. Keputusan yang masih terbuka

- [x] Fase 1 manual dispatch.
- [ ] Trigger otomatis dari branch hotfix.
- [ ] Environment protection/reviewer untuk patch production.
- [ ] Nama branch hotfix final (`hotfix/<app>` vs `release/<app>`).
- [ ] Release workflow dibuat sekarang atau nanti.
- [ ] iOS sekarang atau nanti.
- [x] Service account dan keystore produksi sudah tersedia.
- [x] Release pertama ketiga app sudah dijalankan.
- [ ] Patch pertama diuji lewat workflow GitHub Actions.
- [ ] Branch hotfix per app dibuat dari tag release saat dibutuhkan.
