/// `15000` → `Rp15.000`.
String rupiah(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final position = digits.length - i;
    buffer.write(digits[i]);
    if (position > 1 && position % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${negative ? '-' : ''}Rp$buffer';
}

const _monthNames = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// `DateTime(2026, 7, 30, 9, 5)` → `30 Jul 2026 · 09.05`.
String formatDateTime(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = _monthNames[value.month - 1];
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '$day $month ${value.year} · $hour.$minute';
}

/// Validator wajib isi untuk `TextFormField`.
String? requiredField(String? value) {
  if (value == null || value.trim().isEmpty) return 'Wajib diisi.';
  return null;
}

/// Validator email sederhana — cukup untuk data lokal, backend tetap
/// memvalidasi ulang.
String? emailField(String? value) {
  final empty = requiredField(value);
  if (empty != null) return empty;
  final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  if (!pattern.hasMatch(value!.trim())) return 'Format email belum benar.';
  return null;
}

/// Jumlah pesanan dijaga di rentang 1–99.
int clampQuantity(int value) {
  if (value < 1) return 1;
  if (value > 99) return 99;
  return value;
}
