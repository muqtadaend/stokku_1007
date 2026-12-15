import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_item.dart';
import '../providers/settings_provider.dart';
import '../providers/stock_provider.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/state_views.dart';
import '../widgets/adjust_stock_dialog.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context) {
    final stock = context.watch<StockProvider>();
    final threshold = context.watch<SettingsProvider>().lowStockThreshold;

    if (stock.loading) return const LoadingView();
    if (stock.items.isEmpty) {
      return const EmptyView(
        title: 'Stok masih kosong',
        message: 'Buka tab Katalog, pilih produk, lalu tambahkan ke stok.',
      );
    }

    return Column(
      children: [
        _Summary(
          kinds: stock.items.length,
          units: stock.totalUnits,
          low: stock.lowStockCount(threshold),
          value: stock.totalValue,
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: stock.items.length,
            itemBuilder: (context, i) {
              final item = stock.items[i];
              return Dismissible(
                key: ValueKey('stok-${item.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.only(right: 20),
                  alignment: Alignment.centerRight,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
                confirmDismiss: (_) => _confirmDelete(context, item),
                onDismissed: (_) {
                  context.read<StockProvider>().remove(item);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.name} dihapus dari stok')),
                  );
                },
                child: _StockTile(item: item, threshold: threshold),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<bool> _confirmDelete(BuildContext context, StockItem item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dari stok?'),
        content: Text('${item.name} (${item.quantity} unit) akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.kinds,
    required this.units,
    required this.low,
    required this.value,
  });

  final int kinds;
  final int units;
  final int low;
  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget stat(String label, String text, {Color? color}) => Expanded(
          child: Column(
            children: [
              Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: color),
              ),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        );

    return Card(
      margin: const EdgeInsets.all(12),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Row(
              children: [
                stat('Jenis', '$kinds'),
                stat('Total unit', '$units'),
                stat('Menipis', '$low', color: low > 0 ? scheme.error : null),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Nilai stok: ${rupiah(value)}',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.item, required this.threshold});
  final StockItem item;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final low = item.quantity <= threshold;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showAdjustStockDialog(context, item),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: ProductImage(url: item.imageUrl, label: item.name),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text('${item.category} • ${rupiah(item.sellPrice)}'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Animasi implicit: warna dan ukuran badge berubah mulus saat
              // stok melewati ambang batas "menipis".
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(
                  horizontal: low ? 14 : 10,
                  vertical: low ? 8 : 6,
                ),
                decoration: BoxDecoration(
                  color: low ? scheme.errorContainer : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${item.quantity}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: low
                            ? scheme.onErrorContainer
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                    if (low)
                      Text(
                        'Menipis',
                        style: TextStyle(
                          fontSize: 10,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
