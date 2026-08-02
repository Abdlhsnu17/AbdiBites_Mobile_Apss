# AbdiBites

Aplikasi pemesanan makanan. Satu repo, dua bagian:

| Folder | Isi |
|---|---|
| `lib/`, `android/`, `ios/` | **Aplikasi mobile** Flutter (Android & iOS) |
| `backend/` | **Web + backend** PHP 8 + MySQL yang sudah berjalan (katalog, keranjang, checkout, panel admin) |
| `docs/` | `PRD.md` (dokumen kebutuhan produk) dan gambar cadangan |

Dokumen produk: [`docs/PRD.md`](docs/PRD.md).

## Aplikasi mobile

Target platform hanya **Android dan iOS**; folder `web/`, `linux/`, `macos/`,
dan `windows/` sudah dihapus karena tidak dipakai.

### Susunan `lib/`

| Folder | Isi |
|---|---|
| `theme/` | Token desain (`AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`) dan `buildAppTheme()` |
| `models/` | `Product`, `AppUser`, `CartLine`, `Order` |
| `data/` | Katalog produk beserta helper kategori dan filter |
| `state/` | `AppStore` (data aplikasi) dan `AppScope` (penyalurnya ke pohon widget) |
| `widgets/` | Komponen pakai-ulang: kartu produk, stepper jumlah, empty state, pil status |
| `pages/` | Satu berkas per layar: auth, shell, home, menu, keranjang, checkout, pesanan, profil, admin |
| `utils/` | Format rupiah/tanggal dan validator form |

Warna, jarak, dan radius diambil dari `theme/app_theme.dart` — hindari menulis
angka atau `Color(0x…)` langsung di widget supaya tampilan tetap seragam.

### Kebutuhan

| | |
|---|---|
| Flutter SDK | stabil, dengan Dart sesuai `environment.sdk` di `pubspec.yaml` (`^3.12.2`) |
| Android | SDK API 36 + emulator, atau HP dengan USB debugging |
| iOS | hanya di macOS: Xcode + platform iOS + CocoaPods |

Di mesin ini semuanya sudah terpasang:

| | |
|---|---|
| Flutter | `/Users/abdillah/flutter` — 3.44.2 stable, Dart 3.12.2 |
| Android SDK | `~/Library/Android/sdk` — platform 36, build-tools 36.0.0, emulator |
| Emulator | AVD bernama `abdibites_pixel` (Android 16, API 36, arm64) |
| iOS | Xcode 26.6 + platform iOS 26.5 + CocoaPods 1.17.0 |

`flutter` tidak ada di `PATH` shell non-interaktif. Tambahkan ke `~/.zshrc`:

```bash
export PATH="$HOME/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
```

### Menjalankan

```bash
flutter pub get
flutter devices          # pastikan ada emulator/HP terdeteksi
flutter run              # tambahkan -d <device-id> kalau ada lebih dari satu
```

Menyalakan emulator lebih dulu kalau `flutter devices` masih kosong:

```bash
emulator -avd abdibites_pixel &        # Android
open -a Simulator                      # iOS
```

Cek kesiapan toolchain dan analisis kode:

```bash
flutter doctor
flutter analyze
flutter test
```

### Build rilis

```bash
flutter build apk --release          # Android APK
flutter build appbundle --release    # Android App Bundle (Play Store)
flutter build ipa --release          # iOS (butuh macOS + akun Apple Developer)
```

Build Android rilis masih memakai **debug keystore**
(lihat `signingConfig` di [android/app/build.gradle.kts](android/app/build.gradle.kts)).
Ganti dengan keystore sendiri sebelum publikasi.

### Identitas aplikasi

| | |
|---|---|
| Nama paket Dart | `abdibites` |
| Nama tampil | AbdiBites |
| Application ID (Android) | `com.abdibites.app` |
| Bundle ID (iOS) | `com.abdibites.app` |

## Web + backend

Lihat [`backend/README.md`](backend/README.md). Ringkasnya, dari folder `backend/`:

```bash
./start.sh      # impor database bila perlu, lalu serve di http://localhost:8000
```

## Status aplikasi mobile

Aplikasi mobile Flutter sudah berisi alur lokal: login/register, home, menu,
filter kategori, pencarian, quick view, keranjang, checkout, riwayat pesanan,
profil, dan dashboard admin sederhana. Data produk masih ditanam di aplikasi
dari data awal `backend/database/schema.sql`, sementara gambar menu memakai
asset dari `backend/public/assets/uploads/`.

Login :

| Peran | Email | Password |
|---|---|---|
| Admin | `admin@gmial.com` | `170398` |
| Pembeli | `pembeli@gmial.com` | `170398` |


Pembeli dibuat lewat menu **Register** di aplikasi.

## Langkah selanjutnya

Agar aplikasi mobile memakai database yang sama dengan web PHP:

1. Tambahkan endpoint JSON di `backend/` (mis. `backend/public/api/menu.php`)
   untuk menu, keranjang, dan pesanan.
2. Buat lapisan model + HTTP client di `lib/` yang memanggil endpoint tersebut.
3. Susun layar sesuai alur di [`docs/PRD.md`](docs/PRD.md): menu → keranjang →
   checkout → riwayat pesanan.
