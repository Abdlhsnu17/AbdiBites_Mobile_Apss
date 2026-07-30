import 'package:flutter/material.dart';

import '../data/app_backend.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Satu snackbar seragam untuk seluruh aplikasi. Pesan lama selalu ditutup
/// dulu supaya tidak menumpuk.
void showSnack(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        backgroundColor: isError ? AppColors.danger : AppColors.ink,
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_rounded : icon,
              size: 20,
              color: Colors.white,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}

/// Menjalankan satu perubahan data yang harus lewat server: hasilnya
/// disiarkan ke seluruh layar kalau berhasil, dan muncul sebagai snackbar
/// merah kalau server menolak. Mengembalikan `true` bila berhasil.
Future<bool> runStoreAction(
  BuildContext context,
  AppScope scope,
  Future<void> Function() action, {
  String? successMessage,
  IconData successIcon = Icons.check_circle_rounded,
}) async {
  try {
    await action();
  } on BackendException catch (error) {
    if (context.mounted) showSnack(context, error.message, isError: true);
    return false;
  }

  scope.onChanged();
  if (successMessage != null && context.mounted) {
    showSnack(context, successMessage, icon: successIcon);
  }
  return true;
}
