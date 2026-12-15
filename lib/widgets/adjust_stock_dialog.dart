import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/stock_item.dart';
import '../providers/stock_provider.dart';

Future<void> showAdjustStockDialog(BuildContext context, StockItem item) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AdjustStockDialog(item: item),
  );
}

class _AdjustStockDialog extends StatefulWidget {
  const _AdjustStockDialog({required this.item});
  final StockItem item;

  @override
  State<_AdjustStockDialog> createState() => _AdjustStockDialogState();
}

class _AdjustStockDialogState extends State<_AdjustStockDialog> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _incoming = true;
  String? _error;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = int.tryParse(_amountCtrl.text.trim());
    if (amount == null) {
      setState(() => _error = 'Jumlah harus berupa angka');
      return;
    }
    final stock = context.read<StockProvider>();
    final navigator = Navigator.of(context);
    final error = await stock.adjust(
      widget.item,
      incoming: _incoming,
      amount: amount,
      note: _noteCtrl.text,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data terbaru supaya jumlah yang tampil selalu sesuai.
    final current = context.select<StockProvider, int>((s) {
      final i = s.items.where((e) => e.id == widget.item.id);
      return i.isEmpty ? widget.item.quantity : i.first.quantity;
    });

    return AlertDialog(
      title: Text(widget.item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stok saat ini: $current'),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Masuk'),
                  icon: Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Keluar'),
                  icon: Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_incoming},
              onSelectionChanged: (s) => setState(() {
                _incoming = s.first;
                _error = null;
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Jumlah',
                border: const OutlineInputBorder(),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
