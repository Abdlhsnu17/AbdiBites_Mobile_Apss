import 'package:flutter/material.dart';

import 'data/app_backend.dart';
import 'data/remote_backend.dart';
import 'pages/auth_page.dart';
import 'pages/main_shell.dart';
import 'state/app_scope.dart';
import 'state/app_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AbdiBitesApp());
}

/// Akar aplikasi. [AppStore] hidup di sini; setiap perubahannya disiarkan
/// ke seluruh pohon widget lewat [AppScope].
class AbdiBitesApp extends StatefulWidget {
  const AbdiBitesApp({super.key, this.backend});

  /// Sumber data. Kosong berarti [RemoteBackend], yaitu database `food_db`
  /// lewat `backend/public/api/`. Tes widget mengisinya dengan
  /// `LocalBackend` agar bisa jalan tanpa MySQL.
  final AppBackend? backend;

  @override
  State<AbdiBitesApp> createState() => _AbdiBitesAppState();
}

class _AbdiBitesAppState extends State<AbdiBitesApp> {
  late final AppStore store = AppStore(
    widget.backend ?? const RemoteBackend(),
  );

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    // Backend lokal boleh belum menyala saat app dibuka; `loadProducts`
    // menahan kegagalannya dan katalog seed tetap dipakai.
    await store.loadProducts();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = store.currentUser != null;

    return AppScope(
      store: store,
      onChanged: () => setState(() {}),
      child: MaterialApp(
        title: 'AbdiBites',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: signedIn
              ? const MainShell(key: ValueKey('shell'))
              : const AuthPage(key: ValueKey('auth')),
        ),
      ),
    );
  }
}
