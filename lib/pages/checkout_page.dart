import 'package:flutter/material.dart';

import '../data/app_backend.dart';
import '../models/order.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_feedback.dart';
import '../widgets/surface_card.dart';

/// Pilihan pembayaran. `value` sengaja sama dengan kolom `payment_method`
/// di `backend/database/schema.sql`.
const _paymentMethods = <({String value, String label, IconData icon})>[
  (
    value: 'cash on delivery',
    label: 'Bayar di tempat',
    icon: Icons.payments_outlined,
  ),
  (value: 'credit card', label: 'Kartu kredit', icon: Icons.credit_card),
  (value: 'gopay', label: 'GoPay', icon: Icons.account_balance_wallet_outlined),
  (value: 'ovo', label: 'OVO', icon: Icons.account_balance_wallet_outlined),
];

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;
  String method = _paymentMethods.first.value;
  bool initialized = false;

  /// Menahan ketukan kedua supaya satu keranjang tidak jadi dua pesanan.
  bool submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final user = AppScope.of(context).store.currentUser!;
    nameController = TextEditingController(text: user.name);
    phoneController = TextEditingController(text: user.phone);
    emailController = TextEditingController(text: user.email);
    addressController = TextEditingController(text: user.address);
    initialized = true;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = AppScope.of(context);
    final cart = scope.store.cart;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            const _StepLabel(step: 1, label: 'Ringkasan pesanan'),
            const SizedBox(height: AppSpacing.md),
            SurfaceCard(
              shadow: false,
              child: Column(
                children: [
                  for (final line in cart) ...[
                    Row(
                      children: [
                        Container(
                          height: 26,
                          width: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.brandTint,
                            borderRadius: BorderRadius.circular(AppSpacing.sm),
                          ),
                          child: Text(
                            '${line.quantity}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.brandDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            line.product.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          rupiah(line.subtotal),
                          style: theme.textTheme.titleSmall,
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total bayar',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        rupiah(scope.store.cartTotal),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.brandDark,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const _StepLabel(step: 2, label: 'Data pengiriman'),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama penerima',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: requiredField,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: requiredField,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: emailField,
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: addressController,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alamat pengiriman',
                hintText: 'Nama jalan, nomor rumah, patokan',
                alignLabelWithHint: true,
              ),
              validator: requiredField,
            ),
            const SizedBox(height: AppSpacing.xxl),
            const _StepLabel(step: 3, label: 'Metode pembayaran'),
            const SizedBox(height: AppSpacing.md),
            for (final option in _paymentMethods)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PaymentTile(
                  label: option.label,
                  icon: option.icon,
                  selected: method == option.value,
                  onTap: () => setState(() => method = option.value),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppShadows.bar,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: cart.isEmpty || submitting
                    ? null
                    : () => submit(scope),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 20),
                    const SizedBox(width: AppSpacing.md),
                    Flexible(
                      child: Text(
                        'Buat pesanan · ${rupiah(scope.store.cartTotal)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> submit(AppScope scope) async {
    if (submitting || !formKey.currentState!.validate()) return;
    setState(() => submitting = true);

    final Order order;
    try {
      order = await scope.store.placeOrder(
        name: nameController.text,
        phone: phoneController.text,
        email: emailController.text,
        address: addressController.text,
        paymentMethod: method,
      );
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => submitting = false);
      showSnack(context, error.message, isError: true);
      return;
    }
    scope.onChanged();
    if (!mounted) return;

    // Konfirmasi dulu, tutup halaman setelah lembar konfirmasi ditutup —
    // membalik urutannya membuat `context` di sini sudah tidak terpasang.
    await showOrderPlacedSheet(context, order);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

/// Konfirmasi setelah pesanan tercatat.
Future<void> showOrderPlacedSheet(BuildContext context, Order order) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: const BoxDecoration(
                  color: AppColors.successTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Pesanan diterima', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Nomor pesanan ${order.reference} · ${rupiah(order.total)}. '
                'Pantau statusnya di tab Pesanan.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Selesai'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.step, required this.label});

  final int step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          height: 24,
          width: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.brand,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$step',
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
      ],
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: selected ? AppColors.brandTint : AppColors.surface,
      borderRadius: AppRadius.field,
      shadow: false,
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: selected ? AppColors.brandDark : AppColors.inkMuted,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: selected ? AppColors.brandDark : AppColors.ink,
              ),
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: selected ? AppColors.brand : AppColors.border,
          ),
        ],
      ),
    );
  }
}
