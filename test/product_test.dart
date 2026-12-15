import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stokku_1007/models/product.dart';
import 'package:stokku_1007/services/product_service.dart';

void main() {
  group('Product.fromJson', () {
    test('membaca format JSON buatan sendiri', () {
      final p = Product.fromJson({
        'id': 7,
        'name': 'Teh Botol',
        'category': 'Minuman',
        'price': 6000,
        'image': 'https://x/y.png',
        'supplier': 'PT Tirta',
        'description': 'Manis',
      });
      expect(p.id, 7);
      expect(p.name, 'Teh Botol');
      expect(p.price, 6000);
      expect(p.supplier, 'PT Tirta');
    });

    test('membaca format DummyJSON dan menerapkan pengali harga', () {
      final p = Product.fromJson(
        {'id': 2, 'title': 'Apel', 'price': 2.5, 'thumbnail': 't.png', 'brand': 'Kebun'},
        priceMultiplier: 1000,
      );
      expect(p.name, 'Apel');
      expect(p.imageUrl, 't.png');
      expect(p.supplier, 'Kebun');
      expect(p.price, 2500);
    });
  });

  group('HttpProductService (MockClient, tanpa jaringan)', () {
    test('mengembalikan daftar produk saat status 200', () async {
      final client = MockClient((request) async => http.Response(
            jsonEncode({
              'products': [
                {'id': 1, 'name': 'A', 'price': 1000},
                {'id': 2, 'name': 'B', 'price': 2000},
              ]
            }),
            200,
          ));
      final service = HttpProductService(client: client, url: 'https://test/p');
      final result = await service.fetchProducts();
      expect(result.length, 2);
      expect(result.first.name, 'A');
    });

    test('melempar ProductException saat status bukan 200', () async {
      final client = MockClient((request) async => http.Response('oops', 500));
      final service = HttpProductService(client: client, url: 'https://test/p');
      await expectLater(service.fetchProducts(), throwsA(isA<ProductException>()));
    });

    test('melempar ProductException saat body bukan JSON', () async {
      final client = MockClient((request) async => http.Response('bukan json', 200));
      final service = HttpProductService(client: client, url: 'https://test/p');
      await expectLater(service.fetchProducts(), throwsA(isA<ProductException>()));
    });
  });
}
