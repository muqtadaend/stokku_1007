import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/stock_item.dart';
import '../models/stock_log.dart';
import '../services/stock_repository.dart';

/// State stok toko, dipakai di halaman katalog, stok, detail, dan riwayat.
class StockProvider extends ChangeNotifier {
  StockProvider(this._repo);

  final StockRepository _repo;
  List<StockItem> _items = [];
  List<StockLog> _logs = [];
  bool _loading = true;

  List<StockItem> get items => List.unmodifiable(_items);
  List<StockLog> get logs => List.unmodifiable(_logs);
  bool get loading => _loading;

  int get totalUnits => _items.fold(0, (sum, i) => sum + i.quantity);
  double get totalValue =>
      _items.fold(0.0, (sum, i) => sum + i.quantity * i.sellPrice);
  int lowStockCount(int threshold) =>
      _items.where((i) => i.quantity <= threshold).length;

  /// Jumlah stok sebuah produk katalog; 0 jika belum ada di stok.
  int quantityOf(int productId) {
    for (final i in _items) {
      if (i.productId == productId) return i.quantity;
    }
    return 0;
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _items = await _repo.getAll();
    _logs = await _repo.getLogs();
    _loading = false;
    notifyListeners();
  }

  /// Menambah produk katalog ke stok. Jika sudah ada, jumlahnya ditambah.
  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> addFromProduct(
    Product product,
    int quantity,
    double sellPrice,
  ) async {
    if (quantity <= 0) return 'Jumlah harus lebih dari 0.';
    if (sellPrice < 0) return 'Harga tidak boleh negatif.';

    final now = DateTime.now();
    final index = _items.indexWhere((i) => i.productId == product.id);
    late StockItem saved;

    if (index >= 0) {
      saved = _items[index].copyWith(
        quantity: _items[index].quantity + quantity,
        sellPrice: sellPrice,
        updatedAt: now,
      );
      await _repo.update(saved);
      _items[index] = saved;
    } else {
      saved = await _repo.insert(StockItem(
        productId: product.id,
        name: product.name,
        category: product.category,
        imageUrl: product.imageUrl,
        quantity: quantity,
        sellPrice: sellPrice,
        updatedAt: now,
      ));
      _items.add(saved);
      _items.sort((a, b) => a.name.compareTo(b.name));
    }

    await _addLog(saved, StockLog.incoming, quantity, 'Ditambahkan dari katalog');
    notifyListeners();
    return null;
  }

  /// Mencatat barang masuk ([incoming] = true) atau keluar.
  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> adjust(
    StockItem item, {
    required bool incoming,
    required int amount,
    String note = '',
  }) async {
    if (amount <= 0) return 'Jumlah harus lebih dari 0.';
    if (!incoming && amount > item.quantity) {
      return 'Stok tidak cukup. Tersisa ${item.quantity}.';
    }

    final updated = item.copyWith(
      quantity: incoming ? item.quantity + amount : item.quantity - amount,
      updatedAt: DateTime.now(),
    );
    await _repo.update(updated);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index >= 0) _items[index] = updated;

    await _addLog(
      updated,
      incoming ? StockLog.incoming : StockLog.outgoing,
      amount,
      note.trim().isEmpty ? '-' : note.trim(),
    );
    notifyListeners();
    return null;
  }

  /// Menghapus barang dari stok. Item dibuang dari list lebih dulu supaya
  /// widget Dismissible langsung hilang dari pohon widget.
  Future<void> remove(StockItem item) async {
    _items.removeWhere((i) => i.id == item.id);
    notifyListeners();
    await _repo.delete(item.id!);
    await _addLog(
      item,
      StockLog.outgoing,
      item.quantity,
      'Barang dihapus dari stok',
    );
    notifyListeners();
  }

  Future<void> _addLog(
    StockItem item,
    String type,
    int quantity,
    String note,
  ) async {
    final log = StockLog(
      stockId: item.id ?? 0,
      name: item.name,
      type: type,
      quantity: quantity,
      note: note,
      date: DateTime.now(),
    );
    await _repo.insertLog(log);
    _logs = [log, ..._logs];
  }
}
