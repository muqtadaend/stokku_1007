import 'dart:async';

import 'package:stokku_1007/models/product.dart';
import 'package:stokku_1007/models/stock_item.dart';
import 'package:stokku_1007/models/stock_log.dart';
import 'package:stokku_1007/services/auth_service.dart';
import 'package:stokku_1007/services/product_service.dart';
import 'package:stokku_1007/services/stock_repository.dart';

const sampleProduct = Product(
  id: 1,
  name: 'Beras 5 kg',
  category: 'Sembako',
  price: 78000,
  imageUrl: '',
  supplier: 'CV Tani',
  description: 'Beras pulen',
);

/// Repository di memori (pengganti SQLite) untuk test.
class FakeStockRepository implements StockRepository {
  final List<StockItem> _items = [];
  final List<StockLog> _logs = [];
  int _nextId = 1;

  @override
  Future<List<StockItem>> getAll() async => List.of(_items);

  @override
  Future<StockItem> insert(StockItem item) async {
    final saved = item.copyWith(id: _nextId++);
    _items.add(saved);
    return saved;
  }

  @override
  Future<void> update(StockItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i >= 0) _items[i] = item;
  }

  @override
  Future<void> delete(int id) async => _items.removeWhere((e) => e.id == id);

  @override
  Future<List<StockLog>> getLogs() async => List.of(_logs);

  @override
  Future<void> insertLog(StockLog log) async => _logs.insert(0, log);
}

/// Service katalog palsu: daftar [results] dipakai berurutan, tiap panggilan
/// berikutnya mengambil elemen berikutnya. Exception di-throw.
class FakeProductService implements ProductService {
  FakeProductService(this.results);
  final List<Object> results;
  int calls = 0;

  @override
  Future<List<Product>> fetchProducts() async {
    final r = results[calls < results.length ? calls : results.length - 1];
    calls++;
    if (r is Exception) throw r;
    return r as List<Product>;
  }
}

class FakeAuthService implements AuthService {
  final _controller = StreamController<AuthUser?>.broadcast();
  String? lastEmail;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  @override
  AuthUser? get currentUser => null;

  @override
  Future<void> signIn(String email, String password) async {
    lastEmail = email;
  }

  @override
  Future<void> register(String email, String password) async {
    lastEmail = email;
  }

  @override
  Future<void> signOut() async {}
}
