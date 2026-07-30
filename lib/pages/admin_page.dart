import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/product_image.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/surface_card.dart';

/// Dasbor ringkas untuk akun admin — padanan panel admin di web.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppScope.of(context).store;
    final products = store.products;

    final pendingTotal = store.orders
        .where((order) => order.status == 'pending')
        .fold(0, (sum, order) => sum + order.total);
    final completedTotal = store.orders
        .where((order) => order.status == 'completed')
        .fold(0, (sum, order) => sum + order.total);
    final recentOrders = store.orders.take(5).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.lg,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            Text('Dasbor', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Ringkasan penjualan dan katalog',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            // Tinggi kartu dikunci, rasio dihitung dari lebar yang tersedia —
            // rasio tetap membuat isi kartu terpotong di layar sempit.
            LayoutBuilder(
              builder: (context, constraints) {
                final cellWidth = (constraints.maxWidth - AppSpacing.md) / 2;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: cellWidth / 132,
                  children: [
                    StatCard(
                      label: 'Sedang diproses',
                      value: rupiah(pendingTotal),
                      icon: Icons.schedule_rounded,
                      tint: AppColors.warningTint,
                      iconColor: AppColors.warning,
                    ),
                    StatCard(
                      label: 'Selesai',
                      value: rupiah(completedTotal),
                      icon: Icons.task_alt_rounded,
                      tint: AppColors.successTint,
                      iconColor: AppColors.success,
                    ),
                    StatCard(
                      label: 'Total pesanan',
                      value: '${store.orders.length}',
                      icon: Icons.receipt_long_rounded,
                    ),
                    StatCard(
                      label: 'Akun terdaftar',
                      value: '${store.users.length}',
                      icon: Icons.people_outline_rounded,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Pesanan terbaru',
              subtitle: recentOrders.isEmpty
                  ? 'Belum ada transaksi masuk'
                  : 'Lima transaksi terakhir',
            ),
            const SizedBox(height: AppSpacing.md),
            if (recentOrders.isEmpty)
              SurfaceCard(
                shadow: false,
                child: Row(
                  children: [
                    const Icon(Icons.inbox_outlined, color: AppColors.inkMuted),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Pesanan yang dibuat pembeli akan tampil di sini.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final order in recentOrders)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: SurfaceCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    shadow: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.reference,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${order.userName} · ${formatDateTime(order.placedOn)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              rupiah(order.total),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.brandDark,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            StatusPill.orderStatus(order.status),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: 'Kelola katalog',
              subtitle: '${products.length} menu aktif',
              actionLabel: 'Tambah',
              onAction: () => _openProductForm(context),
            ),
            const SizedBox(height: AppSpacing.md),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              shadow: false,
              child: Column(
                children: [
                  for (var i = 0; i < products.length; i++) ...[
                    if (i > 0) const Divider(),
                    _ProductRow(
                      product: products[i],
                      onEdit: () =>
                          _openProductForm(context, product: products[i]),
                      onDelete: () => _confirmDelete(context, products[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProductForm(
    BuildContext context, {
    Product? product,
  }) async {
    final scope = AppScope.of(context);
    final result = await showModalBottomSheet<_ProductFormResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ProductFormSheet(product: product),
    );
    if (result == null || !context.mounted) return;

    await runStoreAction(
      context,
      scope,
      () => scope.store.saveProduct(
        product: product,
        name: result.name,
        category: result.category,
        price: result.price,
        image: result.image,
      ),
      successMessage: product == null
          ? 'Menu berhasil ditambahkan ke database.'
          : 'Menu diperbarui di database.',
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final scope = AppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('${product.name} akan dihapus dari katalog.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    await runStoreAction(
      context,
      scope,
      () => scope.store.deleteProduct(product),
      successMessage: '${product.name} dihapus dari database.',
      successIcon: Icons.delete_outline_rounded,
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          SizedBox(
            height: 48,
            width: 48,
            child: ProductImage(
              product: product,
              padding: AppSpacing.xs + 2,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  categoryLabel(product.category),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              rupiah(product.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall?.copyWith(
                color: AppColors.brandDark,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            tooltip: 'Edit menu',
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Hapus menu',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _ProductFormResult {
  const _ProductFormResult({
    required this.name,
    required this.category,
    required this.price,
    required this.image,
  });

  final String name;
  final String category;
  final int price;
  final String image;
}

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({this.product});

  final Product? product;

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController imageController;
  late String category;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    nameController = TextEditingController(text: product?.name ?? '');
    priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );
    imageController = TextEditingController(text: product?.image ?? '');
    category = product?.category ?? categories.first;
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final editing = product != null;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.lg,
          AppSpacing.page,
          AppSpacing.xl + viewInsets.bottom,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      editing ? 'Edit menu' : 'Tambah menu',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Kembali',
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama menu',
                  prefixIcon: Icon(Icons.restaurant_menu_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama menu wajib diisi.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final item in categories)
                    DropdownMenuItem(
                      value: item,
                      child: Text(categoryLabel(item)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => category = value);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: priceController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Harga',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null || price <= 0) {
                    return 'Harga harus berupa angka lebih dari 0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: imageController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Nama file foto',
                  hintText: 'contoh: burger-1.png',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama file foto wajib diisi.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final image in availableProductImages)
                    ChoiceChip(
                      label: Text(image),
                      selected: imageController.text.trim() == image,
                      onSelected: (_) {
                        setState(() => imageController.text = image);
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Kembali'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _submit,
                      icon: Icon(
                        editing ? Icons.save_outlined : Icons.add_rounded,
                      ),
                      label: Text(editing ? 'Simpan perubahan' : 'Tambah menu'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (!formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _ProductFormResult(
        name: nameController.text.trim(),
        category: category,
        price: int.parse(priceController.text.trim()),
        image: imageController.text.trim(),
      ),
    );
  }
}
