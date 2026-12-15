import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/catalog_provider.dart';
import '../providers/stock_provider.dart';
import '../utils/format.dart';
import '../widgets/product_image.dart';
import '../widgets/state_views.dart';
import 'product_detail_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            onChanged: context.read<CatalogProvider>().onQueryChanged,
            decoration: const InputDecoration(
              hintText: 'Cari produk...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        if (catalog.status == CatalogStatus.data)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final c in catalog.categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
                    child: FilterChip(
                      label: Text(c),
                      selected: catalog.selectedCategory == c,
                      onSelected: (_) =>
                          context.read<CatalogProvider>().selectCategory(c),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(child: _buildBody(context, catalog)),
      ],
    );
  }

  Widget _buildBody(BuildContext context, CatalogProvider catalog) {
    switch (catalog.status) {
      case CatalogStatus.loading:
        return const LoadingView(message: 'Memuat katalog...');
      case CatalogStatus.error:
        return ErrorView(
          message: catalog.errorMessage,
          onRetry: () => context.read<CatalogProvider>().load(),
        );
      case CatalogStatus.empty:
        return const EmptyView(
          title: 'Katalog kosong',
          message: 'Belum ada produk dari server.',
        );
      case CatalogStatus.data:
        final products = catalog.filtered;
        if (products.isEmpty) {
          return const EmptyView(
            title: 'Produk tidak ditemukan',
            message: 'Ubah kata kunci atau kategori.',
            icon: Icons.search_off,
          );
        }
        return RefreshIndicator(
          onRefresh: () => context.read<CatalogProvider>().load(silent: true),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = (constraints.maxWidth / 180).floor().clamp(2, 6);
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.74,
                ),
                itemCount: products.length,
                itemBuilder: (context, i) => _ProductCard(product: products[i]),
              );
            },
          ),
        );
    }
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final qty = context.select<StockProvider, int>(
      (s) => s.quantityOf(product.id),
    );
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(product: product),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Hero(
                  tag: 'product-${product.id}',
                  child: ProductImage(url: product.imageUrl, label: product.name),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(rupiah(product.price)),
                  if (qty > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Di stok: $qty',
                        style: TextStyle(color: scheme.primary, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
