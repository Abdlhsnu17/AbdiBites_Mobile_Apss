import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'admin_page.dart';
import 'cart_page.dart';
import 'home_page.dart';
import 'menu_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';

/// Kerangka utama setelah login: lima tab pembeli, plus tab admin bila akun
/// yang masuk berperan admin.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  /// Kategori aktif tab menu disimpan di sini supaya beranda bisa membuka
  /// menu yang sudah tersaring.
  String menuCategory = allCategories;

  void goToTab(int value) => setState(() => index = value);

  void openCategory(String category) {
    setState(() {
      menuCategory = category;
      index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final isAdmin = scope.store.currentUser?.isAdmin ?? false;
    final cartCount = scope.store.cartItemCount;

    final pages = <Widget>[
      HomePage(
        onOpenMenu: () => goToTab(1),
        onOpenCart: () => goToTab(2),
        onOpenCategory: openCategory,
      ),
      MenuPage(
        category: menuCategory,
        onCategoryChanged: (value) => setState(() => menuCategory = value),
      ),
      CartPage(onBrowseMenu: () => goToTab(1)),
      OrdersPage(onBrowseMenu: () => goToTab(1)),
      const ProfilePage(),
      if (isAdmin) const AdminPage(),
    ];

    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Home',
      ),
      const NavigationDestination(
        icon: Icon(Icons.restaurant_menu_outlined),
        selectedIcon: Icon(Icons.restaurant_menu_rounded),
        label: 'Menu',
      ),
      NavigationDestination(
        icon: Badge.count(
          count: cartCount,
          isLabelVisible: cartCount > 0,
          backgroundColor: AppColors.brand,
          child: const Icon(Icons.shopping_bag_outlined),
        ),
        selectedIcon: Badge.count(
          count: cartCount,
          isLabelVisible: cartCount > 0,
          backgroundColor: AppColors.brand,
          child: const Icon(Icons.shopping_bag_rounded),
        ),
        label: 'Keranjang',
      ),
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long_rounded),
        label: 'Pesanan',
      ),
      const NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Profil',
      ),
      if (isAdmin)
        const NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights_rounded),
          label: 'Admin',
        ),
    ];

    // Tab admin hilang saat berganti ke akun non-admin — jaga indeks tetap
    // berada di dalam rentang.
    final safeIndex = index.clamp(0, pages.length - 1);

    return Scaffold(
      body: IndexedStack(index: safeIndex, children: pages),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: AppShadows.bar,
        ),
        child: NavigationBar(
          selectedIndex: safeIndex,
          destinations: destinations,
          onDestinationSelected: goToTab,
        ),
      ),
    );
  }
}
