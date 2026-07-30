import 'package:flutter/material.dart';

import 'app_store.dart';

/// Menyalurkan [AppStore] ke seluruh pohon widget. `onChanged` memicu
/// rebuild dari akar aplikasi setelah store berubah.
class AppScope extends InheritedWidget {
  const AppScope({
    required this.store,
    required this.onChanged,
    required super.child,
    super.key,
  });

  final AppStore store;
  final VoidCallback onChanged;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => store != oldWidget.store;
}
