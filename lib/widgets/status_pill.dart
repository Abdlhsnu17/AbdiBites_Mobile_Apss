import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Label kecil berlatar lembut. Dipakai untuk status pesanan, kategori
/// produk, dan penanda ringkas lainnya.
class StatusPill extends StatelessWidget {
  const StatusPill({
    required this.label,
    this.icon,
    this.foreground = AppColors.inkSoft,
    this.background = AppColors.surfaceMuted,
    super.key,
  });

  /// Warna mengikuti arti status pesanan.
  factory StatusPill.orderStatus(String status) {
    return switch (status) {
      'completed' => const StatusPill(
        label: 'Selesai',
        icon: Icons.check_circle_rounded,
        foreground: AppColors.success,
        background: AppColors.successTint,
      ),
      'cancelled' => const StatusPill(
        label: 'Dibatalkan',
        icon: Icons.cancel_rounded,
        foreground: AppColors.danger,
        background: Color(0xFFFCE9E7),
      ),
      _ => const StatusPill(
        label: 'Diproses',
        icon: Icons.schedule_rounded,
        foreground: AppColors.warning,
        background: AppColors.warningTint,
      ),
    };
  }

  final String label;
  final IconData? icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final iconData = icon;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(iconData, size: 14, color: foreground),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          // Pil ini sering duduk di kolom sempit — biarkan labelnya
          // menyusut daripada meluap keluar kartu.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
