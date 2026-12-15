import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/product_service.dart';

enum CatalogStatus { loading, data, empty, error }

/// State katalog: empat keadaan (loading, data, kosong, error) + filter.
class CatalogProvider extends ChangeNotifier {
  CatalogProvider(this._service);

  final ProductService _service;
  Timer? _debounce;

  CatalogStatus _status = CatalogStatus.loading;
  List<Product> _all = [];
  String _errorMessage = '';
  String _query = '';
  String? _category;

  CatalogStatus get status => _status;
  String get errorMessage => _errorMessage;
  String? get selectedCategory => _category;

  List<String> get categories {
    final set = _all.map((p) => p.category).toSet().toList()..sort();
    return set;
  }

  List<Product> get filtered {
    return _all.where((p) {
      final matchCategory = _category == null || p.category == _category;
      final matchQuery =
          _query.isEmpty || p.name.toLowerCase().contains(_query.toLowerCase());
      return matchCategory && matchQuery;
    }).toList();
  }

  /// [silent] = true dipakai pull-to-refresh agar layar tidak berkedip loading.
  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _status = CatalogStatus.loading;
      notifyListeners();
    }
    try {
      _all = await _service.fetchProducts();
      _status = _all.isEmpty ? CatalogStatus.empty : CatalogStatus.data;
    } on ProductException catch (e) {
      _errorMessage = e.message;
      _status = CatalogStatus.error;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan tak terduga.';
      _status = CatalogStatus.error;
    }
    notifyListeners();
  }

  /// Pencarian dengan debounce 300 ms agar tidak memfilter tiap ketikan.
  void onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _query = value.trim();
      notifyListeners();
    });
  }

  void selectCategory(String? category) {
    _category = _category == category ? null : category;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
