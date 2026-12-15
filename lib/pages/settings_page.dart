import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _shopCtrl;

  @override
  void initState() {
    super.initState();
    _shopCtrl = TextEditingController(
      text: context.read<SettingsProvider>().shopName,
    );
  }

  @override
  void dispose() {
    _shopCtrl.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final auth = context.read<AuthService>();
    final navigator = Navigator.of(context);
    // Kembali ke route awal dulu, lalu AuthGate menampilkan LoginPage.
    navigator.popUntil((route) => route.isFirst);
    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final user = context.read<AuthService>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan & Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(user?.email ?? 'Pengguna'),
            subtitle: const Text('Akun yang sedang masuk'),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Mode gelap'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _shopCtrl,
            decoration: InputDecoration(
              labelText: 'Nama toko',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Simpan nama toko',
                icon: const Icon(Icons.check),
                onPressed: () {
                  settings.setShopName(_shopCtrl.text);
                  FocusScope.of(context).unfocus();
                },
              ),
            ),
            onSubmitted: settings.setShopName,
          ),
          const SizedBox(height: 20),
          Text(
            'Batas stok menipis: ${settings.lowStockThreshold} unit',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            min: 1,
            max: 30,
            divisions: 29,
            label: '${settings.lowStockThreshold}',
            value: settings.lowStockThreshold.toDouble(),
            onChanged: (v) => settings.setLowStockThreshold(v.round()),
          ),
          const Text('Barang dengan stok di bawah atau sama dengan batas ini '
              'ditandai "Menipis".'),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
