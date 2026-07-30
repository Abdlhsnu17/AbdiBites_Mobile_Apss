import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abdibites/data/local_backend.dart';
import 'package:abdibites/main.dart';

/// Ukuran layar yang dites: HP kecil, HP umum, dan tablet kecil.
const _screens = <(String, Size)>[
  ('HP kecil', Size(320, 640)),
  ('HP umum', Size(390, 844)),
  ('Tablet', Size(834, 1112)),
];

/// Menelusuri setiap tab sampai ujung bawah. Luapan `RenderFlex` dilaporkan
/// lewat `FlutterError`, jadi tata letak yang jebol otomatis menggagalkan
/// tes ini tanpa perlu assertion tambahan.
void main() {
  for (final (name, size) in _screens) {
    testWidgets('tata letak rapi di $name', (tester) async {
      await _useScreen(tester, size);
      // Backend in-memory: tes tata letak tidak boleh butuh MySQL menyala.
      await tester.pumpWidget(AbdiBitesApp(backend: LocalBackend()));

      await _loginAsAdmin(tester);
      expect(find.text('Administrator'), findsOneWidget);

      // Beranda digulung sampai habis.
      await _scrollToBottom(tester);
      expect(find.text('Menu unggulan'), findsOneWidget);

      // Pintasan kategori dari beranda membuka menu yang sudah tersaring.
      await _scrollToTop(tester);
      await tester.scrollUntilVisible(
        find.text('Drinks'),
        200,
        scrollable: _pageScrollable.first,
      );
      await _tapText(tester, 'Drinks');
      expect(find.text('Sweet Orange Juice'), findsWidgets);
      await _scrollToBottom(tester);

      // Pencarian tanpa hasil menampilkan empty state, lalu direset.
      await tester.enterText(find.byType(TextField).first, 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('Menu tidak ditemukan'), findsOneWidget);
      await _tapText(tester, 'Atur ulang filter');

      // Quick view → tambah ke keranjang.
      await _tapText(tester, 'Sweet Orange Juice');
      await _tapText(tester, 'Tambah · Rp15.000');
      await _settleSnackBar(tester);

      // Keranjang, checkout, sampai lembar konfirmasi.
      await _openTab(tester, Icons.shopping_bag_outlined);
      expect(find.text('Total bayar'), findsOneWidget);
      await _scrollToBottom(tester);
      await _tapText(tester, 'Checkout');

      // Akun admin belum punya alamat tersimpan, jadi wajib diisi di sini.
      final addressField = find.widgetWithText(
        TextFormField,
        'Alamat pengiriman',
      );
      await tester.scrollUntilVisible(
        addressField,
        200,
        scrollable: _pageScrollable.first,
      );
      await tester.enterText(addressField, 'Jl. Mawar No. 1, Jakarta');
      await tester.pumpAndSettle();
      await _scrollToBottom(tester);
      await _tapWidget(
        tester,
        find.textContaining('Buat pesanan'),
        'tombol Buat pesanan',
      );
      await _tapText(tester, 'Selesai');

      // Riwayat, profil, dan dasbor admin.
      await _openTab(tester, Icons.receipt_long_outlined);
      expect(find.text('ABD-0001'), findsOneWidget);
      await _scrollToBottom(tester);

      await _openTab(tester, Icons.person_outline_rounded);
      expect(find.text('Data akun'), findsOneWidget);
      // Halaman `const` di dalam IndexedStack tetap harus ikut segar setelah
      // pesanan baru masuk.
      expect(find.text('Rp15.000'), findsOneWidget);
      await _scrollToBottom(tester);

      await _openTab(tester, Icons.insights_outlined);
      expect(find.text('Dasbor'), findsOneWidget);
      // Dasbor `const` di dalam IndexedStack harus tetap ikut menyegarkan
      // diri setelah pesanan baru masuk.
      expect(find.text('ABD-0001'), findsOneWidget);
      await _scrollToBottom(tester);
    });
  }
}

Future<void> _useScreen(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _loginAsAdmin(WidgetTester tester) async {
  // Akun admin bawaan `schema.sql`, sama seperti yang dipakai website.
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Email'),
    'admin@abdibites.test',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    'admin123',
  );
  await _tapWidget(
    tester,
    find.widgetWithText(FilledButton, 'Masuk'),
    'tombol Masuk',
  );
}

/// Scrollable vertikal terluar halaman — bukan carousel horizontal.
Finder get _pageScrollable => find.byWidgetPredicate(
  (widget) =>
      widget is Scrollable && widget.axisDirection == AxisDirection.down,
);

Future<void> _scrollToBottom(WidgetTester tester) async {
  final scrollable = _pageScrollable;
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable.first, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
}

Future<void> _scrollToTop(WidgetTester tester) async {
  final scrollable = _pageScrollable;
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable.first, const Offset(0, 400));
    await tester.pumpAndSettle();
  }
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tapWidget(tester, find.text(text), 'teks "$text"');

Future<void> _tapWidget(
  WidgetTester tester,
  Finder finder,
  String label,
) async {
  expect(finder, findsWidgets, reason: '$label tidak ada di layar');
  final target = finder.first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, IconData icon) async {
  await tester.tap(find.byIcon(icon).last);
  await tester.pumpAndSettle();
}

/// Snackbar melayang bisa menutupi tombol di bawah layar — tunggu hilang.
Future<void> _settleSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}
