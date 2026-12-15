import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stokku_1007/pages/catalog_page.dart';
import 'package:stokku_1007/pages/login_page.dart';
import 'package:stokku_1007/providers/catalog_provider.dart';
import 'package:stokku_1007/providers/stock_provider.dart';
import 'package:stokku_1007/services/auth_service.dart';
import 'package:stokku_1007/services/product_service.dart';

import 'fakes.dart';

void main() {
  testWidgets('LoginPage menampilkan pesan validasi saat form kosong',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Provider<AuthService>.value(
        value: FakeAuthService(),
        child: const LoginPage(),
      ),
    ));

    final button = find.byKey(const Key('login_button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('LoginPage memanggil signIn saat form valid', (tester) async {
    final auth = FakeAuthService();
    await tester.pumpWidget(MaterialApp(
      home: Provider<AuthService>.value(value: auth, child: const LoginPage()),
    ));

    await tester.enterText(find.byKey(const Key('login_email')), 'a@b.com');
    await tester.enterText(find.byKey(const Key('login_password')), 'rahasia1');
    final button = find.byKey(const Key('login_button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();

    expect(auth.lastEmail, 'a@b.com');
  });

  testWidgets('CatalogPage: error lalu tombol Coba lagi memuat data',
      (tester) async {
    final service = FakeProductService([
      const ProductException('Tidak ada koneksi internet.'),
      [sampleProduct],
    ]);

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => StockProvider(FakeStockRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogProvider(service)..load(),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: CatalogPage())),
    ));
    await tester.pumpAndSettle();

    // Keadaan error + tombol coba lagi
    expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    // Keadaan data
    expect(find.text('Beras 5 kg'), findsOneWidget);
    expect(find.text('Coba lagi'), findsNothing);
    expect(service.calls, 2);
  });
}
