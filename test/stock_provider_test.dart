import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stokku_1007/providers/settings_provider.dart';
import 'package:stokku_1007/providers/stock_provider.dart';

import 'fakes.dart';

void main() {
  group('StockProvider', () {
    late StockProvider provider;

    setUp(() async {
      provider = StockProvider(FakeStockRepository());
      await provider.load();
    });

    test('menambah produk baru ke stok dan mencatat riwayat', () async {
      final error = await provider.addFromProduct(sampleProduct, 10, 80000);
      expect(error, isNull);
      expect(provider.items.length, 1);
      expect(provider.quantityOf(sampleProduct.id), 10);
      expect(provider.logs.length, 1);
      expect(provider.logs.first.isIncoming, isTrue);
    });

    test('menambah produk yang sama menjumlahkan stok', () async {
      await provider.addFromProduct(sampleProduct, 10, 80000);
      await provider.addFromProduct(sampleProduct, 5, 82000);
      expect(provider.items.length, 1);
      expect(provider.quantityOf(sampleProduct.id), 15);
    });

    test('barang keluar melebihi stok ditolak', () async {
      await provider.addFromProduct(sampleProduct, 3, 80000);
      final item = provider.items.first;
      final error = await provider.adjust(item, incoming: false, amount: 5);
      expect(error, isNotNull);
      expect(provider.quantityOf(sampleProduct.id), 3);
    });

    test('barang keluar mengurangi stok', () async {
      await provider.addFromProduct(sampleProduct, 10, 80000);
      final item = provider.items.first;
      final error = await provider.adjust(item, incoming: false, amount: 4);
      expect(error, isNull);
      expect(provider.quantityOf(sampleProduct.id), 6);
    });

    test('hapus menghilangkan barang dari stok', () async {
      await provider.addFromProduct(sampleProduct, 10, 80000);
      await provider.remove(provider.items.first);
      expect(provider.items, isEmpty);
    });
  });

  group('SettingsProvider', () {
    test('menyimpan dan membaca pengaturan dari shared_preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsProvider(prefs);
      expect(settings.darkMode, isFalse);
      expect(settings.lowStockThreshold, 5);

      await settings.setDarkMode(true);
      await settings.setLowStockThreshold(12);

      final reloaded = SettingsProvider(prefs);
      expect(reloaded.darkMode, isTrue);
      expect(reloaded.lowStockThreshold, 12);
    });
  });
}
