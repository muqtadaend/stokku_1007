import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/stock_provider.dart';
import '../utils/format.dart';
import '../widgets/state_views.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<StockProvider>().logs;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Stok')),
      body: logs.isEmpty
          ? const EmptyView(
              title: 'Belum ada riwayat',
              message: 'Barang masuk dan keluar akan tercatat di sini.',
              icon: Icons.history,
            )
          : ListView.separated(
              itemCount: logs.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final log = logs[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: log.isIncoming
                        ? scheme.primaryContainer
                        : scheme.errorContainer,
                    child: Icon(
                      log.isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
                      color: log.isIncoming
                          ? scheme.onPrimaryContainer
                          : scheme.onErrorContainer,
                    ),
                  ),
                  title: Text(log.name),
                  subtitle: Text('${log.note}\n${formatDateTime(log.date)}'),
                  isThreeLine: true,
                  trailing: Text(
                    '${log.isIncoming ? '+' : '-'}${log.quantity}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                );
              },
            ),
    );
  }
}
