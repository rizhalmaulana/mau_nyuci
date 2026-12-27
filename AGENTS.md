# AGENTS.md — MauNyuci Workspace Rules & Context

> Dokumen ini adalah acuan konteks untuk agent/AI dan developer.
> Ringkasnya: **MauNyuci adalah platform laundry multi-app berbasis Flutter
> (mobile-only)**. Backend API TIDAK ada di repo ini.

---

## 1. Struktur Workspace

Monorepo Flutter berisi 4 package:

| Package | Peran | Entry |
|---|---|---|
| `maunyuci_core/` | Shared library: network, storage, database, constants, services, model umum | `lib/maunyuci_core.dart` (barrel export) |
| `maunyuci_customer/` | App customer: pesan laundry, tracking, profil | `lib/main.dart` |
| `maunyuci_store/` | App toko/owner: POS, order, inventori, promo, expense, analitik, printer thermal | `lib/main.dart` |
| `maunyuci_driver/` | App driver: jemput/antar order, update lokasi real-time | `lib/main.dart` |

Tiga app bergantung ke core via path dependency (`maunyuci_core: path: ../maunyuci_core`).
**Urutan `flutter pub get`: core dulu, baru app.**

## 2. Stack

- Flutter/Dart SDK `>=3.0.0 <4.0.0`
- **GetX** (`get`) untuk state management, routing, DI
- **Dio** untuk HTTP; **SignalR** (`signalr_netcore`) untuk realtime
- **Drift + sqlite3** untuk database lokal (cache profil user)
- **flutter_secure_storage** untuk JWT/session
- **Firebase** (core, auth, messaging) + **flutter_local_notifications** untuk push
- **flutter_map + latlong2 + geolocator** untuk peta/lokasi
- **blue_thermal_printer** (store), **flutter_background_service** (driver)
- **Shorebird** OTA di ketiga app (`maunyuci_customer`, `maunyuci_store`,
  `maunyuci_driver`), masing-masing punya `shorebird.yaml` dan `app_id` sendiri
- UI: google_fonts, shimmer, cached_network_image, lottie, fl_chart (store)

## 3. Arsitektur

### Core
```
maunyuci_core/lib/
  constants/   api_constants.dart, app_constants.dart, order_*
  network/     api_client.dart (Dio+interceptor), api_client_network.dart (envelope),
               api_response.dart, signalr_client.dart
  storage/     secure_storage_helper.dart
  database/    app_database.dart (+ generated .g.dart)
  services/    notification_service.dart, permission_service.dart
  ui/          app_colors.dart, app_fonts.dart, responsive_helper.dart,
               custom_text_field.dart, custom_confirm_modal.dart,
               custom_snackbar.dart, custom_error_modal.dart,
               map_picker_view.dart, custom_location_picker.dart (UI bersama)
  data/        address_repository.dart (riwayat alamat)
  helpers/     api_error_helper.dart
  src/models/  order_model, checkout_payload, dashboard_transaction_model
```

### Setiap app (pola sama)
```
lib/
  main.dart                 # init Firebase, notifikasi, handler 401/403, runApp
  app/
    routes/                 # app_routes.dart (path) + app_pages.dart (GetPage + binding)
    modules/<fitur>/
      bindings/             # DI Get.lazyPut
      controllers/          # GetxController (state + orkestrasi)
      views/                # UI
    data/
      providers/            # HTTP via ApiClientNetwork
      repositories/         # normalisasi error, parsing, akses provider
      models/               # model per app (subfolder bila perlu, mis. transaction/)
    core/
      constants/ widgets/ utils/ helpers/ services/
```

**Alur data:** `View → Controller (GetX) → Repository → Provider → ApiClientNetwork → API`.
Jangan lompati layer. Provider/Controller **tidak boleh** memakai Dio langsung.

## 4. Konvensi & Aturan Wajib

1. **Endpoint API:** semua path HARUS didefinisikan di
   `maunyuci_core/lib/constants/api_constants.dart`. Dilarang hardcode string
   endpoint di provider/repository.
2. **Networking:** gunakan `ApiClientNetwork` (`getReq/postReq/putReq/deleteReq`).
   `ApiClient.formDataClient` sudah `@Deprecated` — jangan bypass interceptor.
3. **Response envelope:** backend mengembalikan `{ success, message, data, errors }`.
   Gunakan `ApiResponse<T>` dan `fromJson` per tipe.
4. **Auth/session:** JWT hanya lewat `SecureStorageHelper` (jangan simpan token di
   SharedPreferences/plain text). Header `Authorization: Bearer` dipasang
   interceptor. 401 → refresh token single-flight + retry request; jika gagal →
   `clearAuth()` + redirect login (handler global di `main.dart`).
   403 di app store → paywall premium.
5. **Realtime:** gunakan `SignalRClient` (join/leave order & store group, listener
   DashboardUpdated/ReceiveNotification). Selalu `off` listener saat dispose.
6. **Notifikasi:** gunakan `NotificationService`. Tiap app mengisi
   `onNotificationTap` (redirect via `orderId`) dan `onFcmTokenRefresh`
   (sync ulang token). Jangan parse payload manual di luar service.
7. **Shared code:** widget/theme/logic yang dipakai >1 app WAJIB ke
   `maunyuci_core` (bukan copy-paste). `AppColors`, `AppFonts`, `R`,
   `CustomTextField`, `CustomConfirmModal`, `CustomSnackbar`,
   `CustomErrorModal`, `MapPickerView`, `CustomLocationPicker`,
   `AddressRepository`, dan helper API error sudah dikonsolidasi: file lokal
   di app kini hanya shim `export` — jangan menambah implementasi baru di
   shim. `custom_shimmer` sengaja tetap app-specific (komposisi skeleton per
   layar dengan semantik primitive berbeda).
8. **Routing:** tambah route di `app_routes.dart` DAN `app_pages.dart` (beserta
   binding-nya). Gunakan konstanta `Routes.*`, jangan string literal path.
9. **Module baru:** buat `modules/<nama>/{bindings,controllers,views}` dan
   daftarkan binding di halaman route.
10. **Model:** tempatkan di `data/models/` (subfolder bila perlu, mis.
    `models/transaction/`). Folder legacy `data/model/` sudah dihapus dari
    customer; jangan membuat struktur paralel lagi.
11. **Responsif:** gunakan helper `R` (`R.w`, `R.h`, `R.sp`, `R.r`) untuk ukuran.
12. **Bahasa:** teks UI dan komentar dalam Bahasa Indonesia. Kode/identifier
    dalam Bahasa Inggris.
13. **Backend:** repo ini strictly mobile frontend. Jangan menambahkan server,
    migration, atau konfigurasi backend di sini.
14. **Lint & format:** `flutter analyze` bersih sebelum selesai; ikuti
    `flutter_lints` di masing-masing `analysis_options.yaml`.
15. **Keamanan transport:** jangan pernah mematikan verifikasi sertifikat TLS
    (`badCertificateCallback`, `HttpOverrides` global). Cleartext HTTP hanya
    boleh aktif di build debug (`android/app/src/debug/AndroidManifest.xml`);
    release/profile harus tetap HTTPS-only.
16. **Versioning & rilis:** tiap app punya versi independen
    (`MAJOR.MINOR.PATCH+BUILD`). Patch Shorebird tidak boleh mengubah versi dan
    harus dibuat dari tag release. Ikuti `docs/VERSIONING.md`.
17. **Branch & commit:** wajib membaca `docs/BRANCHING.md` sebelum commit, push,
    release, atau patch otomatis. Jangan push langsung ke `main`; hotfix dibuat
    dari tag release app; jangan pernah memindahkan/menghapus tag release.

## 5. Known Issues / Risk Register (jangan diperluas)

- **[FIXED]** TLS bypass (`HttpOverrides` yang menerima semua sertifikat) di
  customer/store dan cleartext global sudah dihapus. Cleartext kini hanya aktif
  di build debug lewat `android/app/src/debug/AndroidManifest.xml`; release dan
  profile memblokir HTTP. Jangan aktifkan kembali secara global.
- `ApiConstants.bankAccounts = '/api/StoreBankAccount'` tidak konsisten dengan
  `baseUrl` yang sudah berakhiran `/api/` → potensi double prefix.
- **[FIXED]** Versi dependency sudah diselaraskan antar package:
  `connectivity_plus` (tidak dipakai) dihapus, `geolocator` tidak lagi dipin,
  `flutter_lints` seragam ^6.0.0, dan dependency yang di-import langsung
  (`intl`, `uuid`, `image`, `drift`, `flutter_secure_storage`, `firebase_core`)
  kini dideklarasikan.
- Release signing membaca `android/key.properties` (template:
  `key.properties.example`). Tanpa file/keystore valid, release fallback ke
  debug signing. Keystore produksi (`upload-keystore.jks`, alias `upload`, satu
  untuk ketiga app) disimpan di luar repo dan sebagai GitHub Secrets; repo tetap
  hanya berisi template. Release pertama ketiga app `1.0.0+1` sudah aktif di
  Shorebird dengan tag `{customer,store,driver}-v1.0.0+1`; belum ada patch.
- Test coverage masih minim di app: store punya unit test model
  (`store/test/store_bank_account_model_test.dart`); customer dan driver belum
  punya test. Core punya test untuk SignalR, API helper, environment, dan
  widget shared. Refresh-token flow belum punya test otomatis (butuh refactor
  agar penyimpanan token/Dio bisa di-inject).
- **[FIXED]** Konfigurasi environment lewat `--dart-define-from-file`
  (`dart_defines/dev.json` / `prod.json`): `APP_ENV`, `API_BASE_URL`,
  `SIGNALR_HUB_URL`, `CATALOG_ICON_URL`. Default production.
- `expiresAtUtc` disimpan tapi belum dipakai untuk refresh proaktif; refresh
  baru terjadi saat 401. Kontrak response `Auth/refresh-token` belum
  terdokumentasi (parser defensif: `token`/`accessToken`, `refreshToken`,
  `expiresAtUtc`).
- API key LocationIQ masih hardcoded di `GeoConstants` (core) → pindahkan ke
  `--dart-define`/konfigurasi build saat hardening.
- **[FIXED]** Logging raw response API dihapus; log error kini hanya method,
  path, status code, dan tipe error (debug-only).
- **[FIXED]** `POST_NOTIFICATIONS` sudah dideklarasikan di tiga manifest app.
- **[FIXED]** Duplikasi implementasi `AppColors`, `R`, dan `handleApiError`
  sudah disatukan di core; path lama di app kini hanya shim `export`.
- **[FIXED]** `AppFonts` sudah disatukan di core: `GoogleFonts.inter`, getter
  `fInter*` memakai `R.sp` (wajib setelah `R.init`), `interTextTheme` tanpa `R`.
  Customer kini memakai font Inter sungguhan (sebelumnya `fontFamily: 'Inter'`
  tidak dibundel); getter di driver/store kini responsif.

## 6. Commands

```bash
# Setup
cd maunyuci_core && flutter pub get && cd ..
cd maunyuci_customer && flutter pub get   # ulangi untuk driver/store

# Jalankan
flutter run            # dari folder app (default production)
flutter run --dart-define-from-file=../dart_defines/dev.json   # environment dev

# Cek kualitas
flutter analyze
flutter test           # dari package yang memiliki test

# Generate Drift (di core)
dart run build_runner build --delete-conflicting-outputs
```

## 7. Git

- **WAJIB dibaca sebelum commit/push otomatis:** `docs/BRANCHING.md` — aturan
  branch, tag/rilis, layering kode, file terlarang, dan checklist commit/push.
- Ringkasan branch: `main` stabil dan dilindungi (PR + CI); kerja di
  `feat/*`, `fix/*`, `docs/*` dari `main` (umur pendek); hotfix produksi di
  `hotfix/<app>` yang dibuat dari tag `<app>-vX.Y.Z+BUILD`. Jangan push
  langsung ke `main` atau membuat branch `version/*` baru. Branch lama
  `version/1.0.0`, `feature/customer-menu`, `feature/store-menu` bukan pola
  untuk pekerjaan baru.
- Satu repo untuk tiga app + core: isolasi versioning lewat pubspec per app,
  tag berprefix app, `shorebird.yaml`, dan disiplin memilih commit/tag sumber
  build — bukan lewat repo/branch terpisah per app.
- CI/CD: `.github/workflows/` fase 1 (patch manual; panduan di
  `docs/SHOREBIRD_CI.md`), versioning di `docs/VERSIONING.md`, branching di
  `docs/BRANCHING.md`.
- Branch aktif saat audit: `version/1.0.0` (setelah PR ke `main`, gunakan
  `main` untuk pekerjaan baru).
- Repo: `D:\Development\Flutter\mau_nyuci` (Windows, PowerShell)
- Ada perubahan working tree yang sedang dikerjakan user — jangan overwrite
  file yang diubah tanpa membaca diff-nya.
