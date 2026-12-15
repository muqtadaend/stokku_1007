/// Konfigurasi sumber data REST API.
///
/// Katalog produk dibaca dari file JSON di repositori GitHub proyek ini
/// (api_data/products.json). DummyJSON hanya dipakai sebagai cadangan
/// kalau [ownUrl] dikosongkan.
class AppConfig {
  static const String dummyUrl = 'https://dummyjson.com/products?limit=60';

  /// URL JSON milik sendiri (repositori proyek di GitHub).
  static const String ownUrl =
      'https://raw.githubusercontent.com/muqtadaend/stokku_1007/main/api_data/products.json';

  /// Bisa juga ditimpa saat build: --dart-define=PRODUCTS_URL=https://...
  static const String productsUrl = String.fromEnvironment(
    'PRODUCTS_URL',
    defaultValue: ownUrl == '' ? dummyUrl : ownUrl,
  );

  /// DummyJSON memakai dolar, jadi dikali agar tampil seperti rupiah.
  /// JSON buatan sendiri sudah dalam rupiah, jadi pengali = 1.
  static const double priceMultiplier = productsUrl == dummyUrl ? 15000 : 1;

  static const Duration requestTimeout = Duration(seconds: 10);
}