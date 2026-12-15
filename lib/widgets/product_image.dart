import 'package:flutter/material.dart';

/// Gambar network dengan loadingBuilder dan errorBuilder.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.label,
    this.fit = BoxFit.cover,
  });

  final String url;
  final String label;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder(context, Icons.inventory_2_outlined);

    return Image.network(
      url,
      fit: fit,
      semanticLabel: 'Foto $label',
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return Center(
          child: CircularProgressIndicator(
            value: total == null ? null : progress.cumulativeBytesLoaded / total,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(context, Icons.broken_image_outlined),
    );
  }

  Widget _placeholder(BuildContext context, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.secondaryContainer,
      alignment: Alignment.center,
      child: Icon(icon, size: 36, color: scheme.onSecondaryContainer),
    );
  }
}
