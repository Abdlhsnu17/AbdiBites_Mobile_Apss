import 'package:flutter/material.dart';

import '../models/order.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_pill.dart';
import '../widgets/surface_card.dart';

/// Riwayat pesanan, terbaru di atas.
class OrdersPage extends StatelessWidget {
  const OrdersPage({required this.onBrowseMenu, super.key});

  final VoidCallback onBrowseMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orders = AppScope.of(context).store.orders;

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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pesanan', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    orders.isEmpty
                        ? 'Riwayat pesananmu tampil di sini'
                        : '${orders.length} pesanan tercatat',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: orders.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum ada pesanan',
                      message:
                          'Setelah checkout, setiap pesanan akan tercatat lengkap di halaman ini.',
                      actionLabel: 'Mulai pesan',
                      onAction: onBrowseMenu,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        AppSpacing.xxl,
                      ),
                      itemCount: orders.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) =>
                          _OrderCard(order: orders[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      shadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.reference, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      formatDateTime(order.placedOn),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusPill.orderStatus(order.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Text(
                    '${item.quantity}×',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandDark,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      item.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(rupiah(item.subtotal), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          _MetaRow(icon: Icons.place_outlined, text: order.address),
          const SizedBox(height: AppSpacing.sm),
          _MetaRow(
            icon: Icons.account_balance_wallet_outlined,
            text: order.paymentMethod,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${order.itemCount} item',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              Text(
                rupiah(order.total),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.brandDark,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.inkMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
