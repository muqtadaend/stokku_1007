import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/stock_provider.dart';
import '../utils/format.dart';
import '../utils/validators.dart';
import '../widgets/product_image.dart';

/// Data produk dikirim lewat constructor ([product]).
class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _qtyCtrl = TextEditingController(text: '1');
  late final TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(
      text: widget.product.price.round().toString(),
    );
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _addToStock() async {
    if (!_formKey.currentState!.validate()) return;
    final stock = context.read<StockProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final qty = int.parse(_qtyCtrl.text.trim());
    final price = double.parse(_priceCtrl.text.trim());

    final error = await stock.addFromProduct(widget.product, qty, price);
    messenger.showSnackBar(SnackBar(
      content: Text(error ?? '$qty ${widget.product.name} ditambahkan ke stok'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final qty = context.select<StockProvider, int>(
      (s) => s.quantityOf(product.id),
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(product.name, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.4,
              child: Hero(
                tag: 'product-${product.id}',
                child: ProductImage(url: product.imageUrl, label: product.name),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.name, style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(product.category)),
              Chip(
                avatar: const Icon(Icons.local_shipping_outlined, size: 18),
                label: Text(product.supplier),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Harga katalog: ${rupiah(product.price)}',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text('Stok di tokomu saat ini: $qty'),
          if (product.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(product.description),
          ],
          const Divider(height: 32),
          Text('Tambah ke stok', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah masuk',
                    border: OutlineInputBorder(),
                  ),
                  validator: validatePositiveInt,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga jual (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  validator: validatePrice,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _addToStock,
                    icon: const Icon(Icons.add_box_outlined),
                    label: const Text('Tambah ke stok'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
