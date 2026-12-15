# StokKu 1007 — Panduan Setup

Aplikasi pencatatan dan manajemen stok barang toko (Flutter).
Isi paket ini hanya kode (lib, test, assets, pubspec). Folder `android/` dibuat oleh `flutter create`.

## 1. Buat proyek dan tempel kode

```bash
flutter create --org dev.appmob.muqtada stokku_1007
```

Salin isi paket ini ke dalam folder `stokku_1007` hasil perintah di atas, timpa file yang sama
(`pubspec.yaml`, `lib/`, `test/`, `analysis_options.yaml`). Tambahkan juga `assets/` dan `api_data/`.

```bash
cd stokku_1007
flutter pub get
git init && git add . && git commit -m "Inisialisasi proyek StokKu"
```

## 2. Identitas proyek (W10)

Di `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>   <!-- di atas <application> -->
<application android:label="StokKu 1007" ...>
```

applicationId harus `dev.appmob.muqtada.stokku_1007`. Cek di `android/app/build.gradle(.kts)`.

## 3. Firebase (W7)

1. Buat proyek di https://console.firebase.google.com (paket Spark).
2. Authentication → Sign-in method → aktifkan **Email/Password**.
3. Di folder proyek:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Pilih proyekmu dan platform Android. Perintah ini menimpa `lib/firebase_options.dart`
   dan memasang `google-services.json`.
4. Buat satu akun uji lewat halaman Daftar di aplikasi (ingat password-nya untuk ujian).

## 4. Jalankan dan uji

```bash
flutter run
flutter analyze
flutter test
```

## 5. Sumber data REST API (W4)

Bawaan: DummyJSON (tanpa key). Untuk memakai JSON sendiri:

1. Buat repositori GitHub (mis. `stokku-data`), unggah `api_data/products.json`.
2. Isi `ownUrl` di `lib/config.dart` dengan URL raw-nya:
   `https://raw.githubusercontent.com/USERNAME/stokku-data/main/products.json`
3. Isi URL itu di spreadsheet Pendaftaran Tema Proyek.

## 6. APK rilis (W9)

```bash
keytool -genkey -v -keystore %USERPROFILE%\stokku-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias stokku
```
(di Linux/macOS: `-keystore ~/stokku-release.jks`)

Buat `android/key.properties` (JANGAN di-commit):

```
storePassword=PASSWORD_KAMU
keyPassword=PASSWORD_KAMU
keyAlias=stokku
storeFile=C:/Users/NAMA/stokku-release.jks
```

Di `android/app/build.gradle.kts` (di paling atas tambahkan import, lalu tambahkan blok di dalam `android { }`):

```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}
```

Ikon aplikasi dan build:

```bash
dart run flutter_launcher_icons
flutter build apk --release --target-platform android-arm64
```

APK ada di `build/app/outputs/flutter-apk/app-release.apk`. Ganti nama menjadi
`AppMob-UAS-2411531007-MuqtadaAsSakhranie.apk`. Pastikan `key.properties` dan `*.jks` tidak masuk Git.

## 7. Peta fitur wajib ke file (untuk penelusuran kode)

| Fitur | File utama |
|---|---|
| W1 Navigasi + passing data | `pages/login_page`, `register_page`, `product_detail_page` (constructor `product`), `settings_page`, `auth_gate` |
| W2 List/grid + gambar | `pages/catalog_page` (GridView.builder), `pages/stock_page` (ListView.builder), `widgets/product_image` (loading/errorBuilder), `assets/images/logo.png`, font Poppins |
| W3 Provider | `providers/stock_provider` (dipakai catalog, detail, stok, riwayat), `settings_provider`, `catalog_provider`; `main.dart` (MultiProvider) |
| W4 REST API | `models/product.dart` (fromJson), `services/product_service.dart` (statusCode, timeout), `providers/catalog_provider` + `widgets/state_views` (4 keadaan) |
| W5 Penyimpanan lokal | `services/stock_repository.dart` (SQLite: tambah, tampil, ubah, hapus), `providers/settings_provider` (shared_preferences) |
| W6 Animasi + gesture | Hero di `catalog_page` dan `product_detail_page`; `AnimatedContainer` di `stock_page`; `Dismissible` swipe-to-delete; `RefreshIndicator` |
| W7 Firebase Auth | `services/auth_service.dart`, `pages/auth_gate.dart` (authStateChanges), `login_page`, `register_page` |
| W8 Pengujian | `test/product_test.dart`, `stock_provider_test.dart`, `widget_test.dart` (memakai fake/MockClient) |
| W9 APK rilis | langkah nomor 6 di atas |
| W10 Identitas | langkah nomor 2 di atas |

Bonus yang sudah ada: pencarian dengan debounce (`catalog_provider.onQueryChanged`)
dan tata letak responsif dengan `LayoutBuilder` (`catalog_page`).

## 8. Skema database lokal (untuk laporan)

Versi database: 1 (`stokku.db`)

- `stok(id, product_id UNIQUE, nama, kategori, image_url, jumlah, harga_jual, updated_at)`
- `riwayat(id, stok_id, nama, tipe, jumlah, catatan, tanggal)`

Key shared_preferences: `dark_mode` (bool), `low_stock_threshold` (int), `shop_name` (String).
