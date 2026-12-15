/// Konfigurasi sumber data REST API.
///
/// Secara bawaan aplikasi membaca katalog dari DummyJSON (tanpa API key).
/// Setelah file `api_data/products.json` kamu hosting di GitHub, isi [ownUrl]
/// dengan URL raw-nya, misalnya:
/// https://raw.githubusercontent.com/USERNAME/stokku-data/main/products.json
class AppConfig {
  static const String dummyUrl = 'https://dummyjson.com/products?limit=60';

  /// Isi dengan URL JSON milikmu sendiri.
  static const String ownUrl = '';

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
