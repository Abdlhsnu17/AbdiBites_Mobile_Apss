import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abdibites/data/local_backend.dart';
import 'package:abdibites/main.dart';

void main() {
  testWidgets('halaman awal menampilkan login aplikasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(AbdiBitesApp(backend: LocalBackend()));

    expect(find.text('AbdiBites'), findsWidgets);
    expect(find.text('Pesan makanan favoritmu lebih cepat'), findsOneWidget);
    expect(find.text('Masuk sebagai pembeli'), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Daftar'), findsOneWidget);
  });

  testWidgets('register pembeli membuka menu mobile', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(AbdiBitesApp(backend: LocalBackend()));

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama'),
      'Abdillah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor HP'),
      '081234567890',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'abdillah@example.test',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi password'),
      'password123',
    );
    final daftarButton = find.widgetWithText(FilledButton, 'Daftar');
    await tester.ensureVisible(daftarButton);
    await tester.tap(daftarButton);
    await tester.pumpAndSettle();

    expect(find.text('Menu unggulan'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });
}
