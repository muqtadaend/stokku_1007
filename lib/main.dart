import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'providers/catalog_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/stock_provider.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/stock_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    runApp(_StartupErrorApp(message: 'Firebase gagal diinisialisasi: $e'));
    return;
  }

  final prefs = await SharedPreferences.getInstance();

  runApp(StokKuApp(
    auth: FirebaseAuthService(),
    prefs: prefs,
    productService: HttpProductService(),
    stockRepository: SqliteStockRepository(),
  ));
}

/// Semua dependensi diterima lewat constructor agar bisa diganti fake di test.
class StokKuApp extends StatelessWidget {
  const StokKuApp({
    super.key,
    required this.auth,
    required this.prefs,
    required this.productService,
    required this.stockRepository,
  });

  final AuthService auth;
  final SharedPreferences prefs;
  final ProductService productService;
  final StockRepository stockRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: auth),
        ChangeNotifierProvider(create: (_) => SettingsProvider(prefs)),
        ChangeNotifierProvider(create: (_) => StockProvider(stockRepository)..load()),
        ChangeNotifierProvider(create: (_) => CatalogProvider(productService)..load()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'StokKu',
            debugShowCheckedModeBanner: false,
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            theme: _buildTheme(Brightness.light),
            darkTheme: _buildTheme(Brightness.dark),
            home: const AuthGate(),
          );
        },
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F766E),
        brightness: brightness,
      ),
    );
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(message, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
