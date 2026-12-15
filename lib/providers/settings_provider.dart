import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi yang disimpan di shared_preferences.
/// Key: dark_mode, low_stock_threshold, shop_name.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : _darkMode = _prefs.getBool(keyDarkMode) ?? false,
        _lowStockThreshold = _prefs.getInt(keyThreshold) ?? 5,
        _shopName = _prefs.getString(keyShopName) ?? 'Toko Saya';

  static const String keyDarkMode = 'dark_mode';
  static const String keyThreshold = 'low_stock_threshold';
  static const String keyShopName = 'shop_name';

  final SharedPreferences _prefs;
  bool _darkMode;
  int _lowStockThreshold;
  String _shopName;

  bool get darkMode => _darkMode;
  int get lowStockThreshold => _lowStockThreshold;
  String get shopName => _shopName;

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _prefs.setBool(keyDarkMode, value);
  }

  Future<void> setLowStockThreshold(int value) async {
    _lowStockThreshold = value;
    notifyListeners();
    await _prefs.setInt(keyThreshold, value);
  }

  Future<void> setShopName(String value) async {
    final name = value.trim().isEmpty ? 'Toko Saya' : value.trim();
    _shopName = name;
    notifyListeners();
    await _prefs.setString(keyShopName, name);
  }
}
