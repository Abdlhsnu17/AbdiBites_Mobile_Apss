import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_theme.dart';

/// Foto produk dari `backend/public/assets/uploads/` di atas latar hangat.
/// Aset yang hilang diganti ikon, bukan kotak error merah.
class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.product,
    this.padding = AppSpacing.md,
    this.borderRadius,
    this.background = AppColors.surfaceMuted,
    super.key,
  });

  final Product product;
  final double padding;
  final BorderRadius? borderRadius;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: borderRadius ?? AppRadius.card,
      ),
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: product.hasRemoteImage
            ? Image.network(
                product.imageUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const _ImageFallback(),
              )
            : Image.asset(
                product.assetPath,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const _ImageFallback(),
              ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(
        Icons.restaurant_rounded,
        size: 32,
        color: AppColors.inkMuted,
      ),
    );
  }
}
