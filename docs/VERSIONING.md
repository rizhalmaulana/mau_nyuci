# Versioning & Release MauNyuci

Dokumen ini mengatur versioning tiga aplikasi (customer, store, driver) serta
alur rilis dan patch, termasuk Shorebird code push.
Desain workflow CI/CD-nya ada di `docs/SHOREBIRD_CI.md`; aturan branch dan
layering sebelum commit/push ada di `docs/BRANCHING.md`.

## Prinsip

- Setiap app adalah produk terpisah dengan `pubspec.yaml` sendiri → **versi
  tidak harus sama antar app**.
- Shorebird melacak update per `app_id` (satu app_id per aplikasi), sehingga
  tiga app = tiga track rilis independen.
- Source of truth versi: `version:` di `pubspec.yaml` masing-masing app.
- Format: `MAJOR.MINOR.PATCH+BUILD` (SemVer + build number Android).

## Matriks versi

| App | Package | Versi efektif saat ini | Shorebird |
|---|---|---|---|
| Customer | `maunyuci_customer` | `1.0.0+1` (eksplisit) | Release `1.0.0+1` aktif (tag `customer-v1.0.0+1`) |
| Store | `maunyuci_store` | `1.0.0+1` (eksplisit) | Release `1.0.0+1` aktif (tag `store-v1.0.0+1`) |
| Driver | `maunyuci_driver` | `1.0.0+1` (eksplisit) | Release `1.0.0+1` aktif (tag `driver-v1.0.0+1`) |

Perbarui tabel ini setiap rilis, atau ganti dengan tautan ke halaman release.

## Aturan kenaikan versi

| Jenis perubahan | Aksi versi | Bisa lewat patch Shorebird? |
|---|---|---|
| Bugfix Dart murni | Tidak perlu bump; patch ke release yang sama | Ya |
| Fitur baru (Dart) | MINOR, release penuh | Tidak (kebijakan: patch hanya untuk perbaikan) |
| Tambah/ubah plugin, native code, manifest, Gradle, Firebase config, Flutter SDK | MINOR/MAJOR, release penuh | Tidak |
| Perubahan kontrak API backend yang breaking | MAJOR + koordinasi ketiga app | Tidak |
| Setiap release penuh | `BUILD` naik minimal +1, tidak pernah dipakai ulang | — |

Aturan tambahan:

- **Jangan pernah menurunkan** versi atau build number.
- `BUILD` wajib naik untuk setiap release penuh (juga tuntutan Google Play).
- Patch Shorebird **tidak mengubah** `version:` di pubspec. Nomor patch
  dikelola Shorebird, bukan build number Android.

## Aturan patch Shorebird

- Patch hanya boleh berisi perubahan Dart (dan aset yang didukung versi
  Shorebird terkait). Perubahan native/plugin/manifest/Gradle/Firebase/Flutter
  SDK wajib release penuh.
- Buat patch dari **tag release** yang dipatch, bukan dari HEAD yang sudah maju.
- Jangan ubah `version:` saat membuat patch.
- Alur: `shorebird patch android --dart-define-from-file=../dart_defines/prod.json`
  → `shorebird preview` → rollout bertahap.
- Release harus memakai Flutter dan argumen defines yang sama dengan patch.
  Untuk awal: `--flutter-version=3.32.7` dan
  `--dart-define-from-file=../dart_defines/prod.json`.
- Release harus dibangun dengan `shorebird release`, bukan `flutter build`,
  karena memakai Flutter fork bawaan Shorebird.
- `shorebird.yaml` berisi `app_id` (bukan rahasia) dan harus terdaftar di
  `assets:` pada pubspec app terkait.

## Tag git

Format: `<app>-v<versi>`, contoh:

```
customer-v1.8.2+34
store-v2.3.0+12
driver-v1.1.5+7
```

Gunakan annotated tag pada commit yang dipakai untuk release. Patch selalu
diambil dari tag ini.

## Checklist rilis per app

1. Pastikan working tree bersih dan berada di commit yang diinginkan.
2. Bump versi/build di `pubspec.yaml` app tersebut (release penuh).
3. Jalankan `flutter analyze` dan `flutter test`.
4. Jalankan release dari folder app dengan argumen yang akan dipakai patch:
   `shorebird release android --flutter-version=3.32.7 --dart-define-from-file=../dart_defines/prod.json`.
5. Tag git `app-vX.Y.Z+BUILD`.
6. Unggah AAB ke Play Store bila perlu.
7. Untuk hotfix: checkout tag, perbaiki, jalankan
   `shorebird patch android --dart-define-from-file=../dart_defines/prod.json`,
   `shorebird preview`, lalu rollout.

## Kompatibilitas lintas app

- Backend adalah titik temu. Dokumentasikan **minimum versi per app** dan
  kembalikan pesan upgrade yang jelas bila client di bawah minimum.
- Saat kontrak API berubah, tentukan minimum versi baru untuk ketiga app —
  tetapi nomor versi tiap app tetap boleh berbeda.
- Nama rilis marketing boleh sama; versi teknis tetap independen.

## Catatan kondisi saat ini

- Ketiga app memakai `version: 1.0.0+1` eksplisit di pubspec.
- Ketiga app sudah terdaftar di Shorebird (`app_id` ada di `shorebird.yaml`
  masing-masing dan file itu sudah masuk `assets:` pubspec).
- Release pertama ketiga app `1.0.0+1` (Flutter 3.32.7) sudah aktif di Shorebird
  dan diberi tag masing-masing: `customer-v1.0.0+1` (AAB 65.3 MB),
  `store-v1.0.0+1` (62.9 MB), `driver-v1.0.0+1` (60.1 MB). Ketiganya ditandatangani
  keystore produksi yang sama. Belum ada patch. CLI Shorebird 1.6.138 defaultnya
  membawa Flutter 3.47.9, jadi `--flutter-version=3.32.7` tetap wajib saat
  release.
- `shorebird init` sempat melaporkan "no Java runtime found" saat deteksi
  flavor Android. Flavor belum dipakai; JDK 17 kini terdeteksi saat release.
- Keystore produksi (`upload-keystore.jks`, alias `upload`, satu untuk tiga
  app) disimpan di luar repo dan sebagai GitHub Secrets. `android/key.properties`
  tiap app menunjuk ke keystore tersebut dan sudah di-ignore git.
- Workflow GitHub Actions fase 1 (patch manual) sudah ada di
  `.github/workflows/`; status dan langkah persiapannya ada di
  `docs/SHOREBIRD_CI.md`.
