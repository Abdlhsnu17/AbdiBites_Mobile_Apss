import 'package:flutter/material.dart';

import '../data/app_backend.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_feedback.dart';

/// Layar masuk dan daftar. Satu form yang berganti bidang isian sesuai mode,
/// jadi berpindah tab tidak menghapus email yang sudah diketik.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool registerMode = false;
  bool obscurePassword = true;

  /// Menahan ketukan kedua selagi permintaan ke server belum selesai.
  bool submitting = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: _AuthHero()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xxl,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            sliver: SliverList.list(
              children: [
                _AuthIntro(registerMode: registerMode),
                const SizedBox(height: AppSpacing.xl),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      if (registerMode) ...[
                        TextFormField(
                          controller: nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nama',
                            hintText: 'Nama lengkap sesuai identitas',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: requiredField,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Nomor HP',
                            hintText: '08xxxxxxxxxx',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: requiredField,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          hintText: 'nama@email.com',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                        validator: emailField,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        textInputAction: registerMode
                            ? TextInputAction.next
                            : TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => obscurePassword = !obscurePassword,
                            ),
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            tooltip: obscurePassword
                                ? 'Tampilkan password'
                                : 'Sembunyikan password',
                          ),
                        ),
                        validator: requiredField,
                      ),
                      if (registerMode) ...[
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          controller: confirmController,
                          obscureText: obscurePassword,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            labelText: 'Konfirmasi password',
                            prefixIcon: Icon(Icons.lock_reset_rounded),
                          ),
                          validator: requiredField,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xxl),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: submitting ? null : () => submit(scope),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(registerMode ? 'Daftar' : 'Masuk'),
                              const SizedBox(width: AppSpacing.sm),
                              if (submitting)
                                const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _AuthActions(
                        registerMode: registerMode,
                        onSwitchMode: () {
                          formKey.currentState?.reset();
                          setState(() => registerMode = !registerMode);
                        },
                        onUseAdmin: registerMode
                            ? null
                            : () {
                                emailController.text = 'admin@abdibites.test';
                                passwordController.text = 'admin123';
                                showSnack(
                                  context,
                                  'Akun admin diisi. Tekan Masuk untuk lanjut.',
                                  icon: Icons.admin_panel_settings_rounded,
                                );
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> submit(AppScope scope) async {
    if (submitting || !formKey.currentState!.validate()) return;
    setState(() => submitting = true);

    try {
      if (registerMode) {
        await scope.store.register(
          name: nameController.text,
          email: emailController.text,
          phone: phoneController.text,
          password: passwordController.text,
          confirmPassword: confirmController.text,
        );
      } else {
        await scope.store.login(emailController.text, passwordController.text);
      }
      scope.onChanged();
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => submitting = false);
      showSnack(context, error.message, isError: true);
    }
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.xl),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.xxxl,
            AppSpacing.page,
            AppSpacing.xxxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.restaurant_menu_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'AbdiBites',
                style: theme.textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Pesan makanan favoritmu lebih cepat',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthIntro extends StatelessWidget {
  const _AuthIntro({required this.registerMode});

  final bool registerMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          registerMode ? 'Buat akun pembeli' : 'Masuk sebagai pembeli',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          registerMode
              ? 'Daftar sekali, lalu pesan menu favorit tanpa isi data berulang.'
              : 'Gunakan email dan password untuk lanjut ke menu, keranjang, dan pesananmu.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _AuthActions extends StatelessWidget {
  const _AuthActions({
    required this.registerMode,
    required this.onSwitchMode,
    required this.onUseAdmin,
  });

  final bool registerMode;
  final VoidCallback onSwitchMode;
  final VoidCallback? onUseAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          children: [
            Text(
              registerMode ? 'Sudah punya akun?' : 'Belum punya akun?',
              style: theme.textTheme.bodySmall,
            ),
            TextButton(
              onPressed: onSwitchMode,
              child: Text(registerMode ? 'Masuk' : 'Daftar'),
            ),
          ],
        ),
        if (onUseAdmin != null) ...[
          const SizedBox(height: AppSpacing.xs),
          TextButton.icon(
            onPressed: onUseAdmin,
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: const Text('Masuk sebagai admin'),
          ),
        ],
      ],
    );
  }
}
