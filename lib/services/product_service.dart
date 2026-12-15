import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/product.dart';

class ProductException implements Exception {
  const ProductException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Kontrak service katalog. Dibuat abstrak agar mudah diganti fake saat test.
abstract class ProductService {
  Future<List<Product>> fetchProducts();
}

/// Mengambil katalog produk lewat HTTP GET (JSON).
class HttpProductService implements ProductService {
  HttpProductService({http.Client? client, String? url})
      : _client = client ?? http.Client(),
        _url = url ?? AppConfig.productsUrl;

  final http.Client _client;
  final String _url;

  @override
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client
          .get(Uri.parse(_url))
          .timeout(AppConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw ProductException(
          'Server menjawab dengan kode ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);
      List<dynamic>? list;
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map && decoded['products'] is List) {
        list = decoded['products'] as List<dynamic>;
      }
      if (list == null) {
        throw const ProductException('Format data dari server tidak dikenali.');
      }

      return list
          .whereType<Map<String, dynamic>>()
          .map((j) => Product.fromJson(
                j,
                priceMultiplier: AppConfig.priceMultiplier,
              ))
          .toList();
    } on TimeoutException {
      throw const ProductException(
        'Koneksi terlalu lama. Periksa internetmu lalu coba lagi.',
      );
    } on SocketException {
      throw const ProductException(
        'Tidak ada koneksi internet. Periksa jaringanmu.',
      );
    } on http.ClientException {
      throw const ProductException(
        'Tidak ada koneksi internet. Periksa jaringanmu.',
      );
    } on FormatException {
      throw const ProductException('Data dari server rusak (bukan JSON valid).');
    } on TypeError {
      throw const ProductException('Struktur data dari server tidak sesuai.');
    }
  }
}
