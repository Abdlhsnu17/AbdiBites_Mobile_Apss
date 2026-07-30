import 'package:flutter/material.dart';

import '../models/cart_line.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/surface_card.dart';
import 'checkout_page.dart';

/// Keranjang belanja: ubah jumlah, geser untuk hapus, lalu lanjut checkout.
class CartPage extends StatelessWidget {
  const CartPage({required this.onBrowseMenu, super.key});

  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = AppScope.of(context);
    final cart = scope.store.cart;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.lg,
                AppSpacing.page,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Keranjang', style: theme.textTheme.headlineSmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          cart.isEmpty
                              ? 'Belum ada menu yang dipilih'
                              : '${scope.store.cartItemCount} item siap dipesan',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (cart.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        scope.store.cart.clear();
                        scope.onChanged();
                        showSnack(
                          context,
                          'Keranjang dikosongkan.',
                          icon: Icons.delete_outline_rounded,
                        );
                      },
                      child: const Text('Kosongkan'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: cart.isEmpty
                  ? EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Keranjang masih kosong',
                      message:
                          'Tambahkan menu favoritmu, lalu selesaikan pesanan di sini.',
                      actionLabel: 'Jelajahi menu',
                      onAction: onBrowseMenu,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        AppSpacing.xxl,
                      ),
                      itemCount: cart.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) =>
                          _CartTile(line: cart[index]),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cart.isEmpty ? null : const _CheckoutBar(),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = AppScope.of(context);

    return Dismissible(
      key: ValueKey(line.product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: AppRadius.card,
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        runStoreAction(
          context,
          scope,
          () => scope.store.removeFromCart(line.product),
          successMessage: '${line.product.name} dihapus.',
          successIcon: Icons.delete_outline_rounded,
        );
      },
      child: SurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        shadow: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 76,
              width: 76,
              child: ProductImage(
                product: line.product,
                padding: AppSpacing.sm,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${rupiah(line.product.price)} / porsi',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      QuantityStepper(
                        quantity: line.quantity,
                        compact: true,
                        onDecrease: () => runStoreAction(
                          context,
                          scope,
                          () => scope.store.setQuantity(
                            line.product,
                            line.quantity - 1,
                          ),
                        ),
                        onIncrease: () => runStoreAction(
                          context,
                          scope,
                          () => scope.store.setQuantity(
                            line.product,
                            line.quantity + 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      // Layar 320px tidak menyisakan banyak ruang di samping
                      // stepper — subtotal mengecil daripada meluap.
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            rupiah(line.subtotal),
                            maxLines: 1,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.brandDark,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppScope.of(context).store;

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: AppShadows.bar,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              // Kolom harga yang menyusut, tombol memakai lebar alaminya —
              // kebalikannya membuat tombol kehabisan ruang saat total panjang.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total bayar', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        rupiah(store.cartTotal),
                        maxLines: 1,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.brandDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const CheckoutPage()),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Checkout'),
                    SizedBox(width: AppSpacing.sm),
                    Icon(Icons.arrow_forward_rounded, size: 20),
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
