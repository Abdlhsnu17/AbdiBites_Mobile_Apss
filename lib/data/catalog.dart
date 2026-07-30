import 'package:flutter/material.dart';

import '../models/product.dart';

/// Salinan data awal `INSERT INTO products` di
/// `backend/database/schema.sql`. Diganti hasil endpoint JSON begitu
/// backend menyediakannya.
const catalog = <Product>[
  Product(
    id: 1,
    name: 'Sweet Orange Juice',
    category: 'yummy drinks',
    price: 15000,
    image: 'sweet orange juice.png',
  ),
  Product(
    id: 2,
    name: 'Infused Water',
    category: 'yummy drinks',
    price: 24000,
    image: 'infused water.png',
  ),
  Product(
    id: 3,
    name: 'Velvet Coffee',
    category: 'yummy drinks',
    price: 20000,
    image: 'Velvet Coffee.png',
  ),
  Product(
    id: 4,
    name: 'Green Lemon Cocktail',
    category: 'yummy drinks',
    price: 28000,
    image: 'green lemon cocktail.png',
  ),
  Product(
    id: 5,
    name: 'Ultimate Cheese Burger',
    category: 'yummy food',
    price: 30000,
    image: 'burger-1.png',
  ),
  Product(
    id: 6,
    name: 'Meat Lover Pizza',
    category: 'yummy food',
    price: 45000,
    image: 'pizza-3.png',
  ),
  Product(
    id: 7,
    name: 'Supreme Pepperoni Pizza',
    category: 'yummy food',
    price: 40000,
    image: 'Pizza Pepperoni.png',
  ),
  Product(
    id: 8,
    name: 'Salmon Crispy Burger',
    category: 'yummy food',
    price: 37000,
    image: 'salmon crispy burger.png',
  ),
  Product(
    id: 9,
    name: 'Seafood Delight Noodle',
    category: 'yummy dishes',
    price: 28000,
    image: 'Seafood_Delight_Noodles2-removebg-preview.png',
  ),
  Product(
    id: 10,
    name: 'Spaghetti Supreme',
    category: 'yummy dishes',
    price: 27000,
    image: 'Spaghetti Supreme.png',
  ),
  Product(
    id: 11,
    name: 'Shoyu Ramen',
    category: 'yummy dishes',
    price: 28000,
    image: 'Ramen Tempura Sushi Miso soup.png',
  ),
  Product(
    id: 12,
    name: 'Strawberry Cheesecake',
    category: 'yummy desserts',
    price: 23000,
    image: 'Strawberry-Cheesecake-Parfait.png',
  ),
  Product(
    id: 13,
    name: 'Molten Chocolate Cake',
    category: 'yummy desserts',
    price: 27000,
    image: 'Molten chocolate cake.png',
  ),
];

const categories = <String>[
  'yummy food',
  'yummy dishes',
  'yummy drinks',
  'yummy desserts',
];

const availableProductImages = <String>[
  'sweet orange juice.png',
  'infused water.png',
  'Velvet Coffee.png',
  'green lemon cocktail.png',
  'burger-1.png',
  'pizza-3.png',
  'Pizza Pepperoni.png',
  'salmon crispy burger.png',
  'Seafood_Delight_Noodles2-removebg-preview.png',
  'Spaghetti Supreme.png',
  'Ramen Tempura Sushi Miso soup.png',
  'Strawberry-Cheesecake-Parfait.png',
  'Molten chocolate cake.png',
];

/// Nilai semu untuk chip "semua" di halaman menu — tidak pernah cocok dengan
/// kolom `category` mana pun, jadi aman dipakai sebagai penanda "tanpa filter".
const allCategories = 'semua';

/// Daftar chip filter: "semua" di depan, lalu kategori sesungguhnya.
const categoryFilters = <String>[allCategories, ...categories];

/// `yummy drinks` → `Yummy Drinks`, untuk ditampilkan sebagai label.
String categoryLabel(String category) => category
    .split(' ')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

/// Label pendek untuk chip dan kartu — `yummy drinks` → `Drinks`.
String categoryShortLabel(String category) {
  if (category == allCategories) return 'Semua';
  final label = categoryLabel(category);
  const prefix = 'Yummy ';
  return label.startsWith(prefix) ? label.substring(prefix.length) : label;
}

/// Ikon pendamping tiap kategori.
IconData categoryIcon(String category) => switch (category) {
  'yummy food' => Icons.lunch_dining_outlined,
  'yummy dishes' => Icons.ramen_dining_outlined,
  'yummy drinks' => Icons.local_cafe_outlined,
  'yummy desserts' => Icons.cake_outlined,
  _ => Icons.grid_view_rounded,
};

/// Katalog yang sudah disaring kategori dan kata kunci pencarian.
List<Product> filterCatalog({
  required List<Product> products,
  String category = allCategories,
  String query = '',
}) {
  final keyword = query.trim().toLowerCase();
  return products.where((product) {
    final matchesCategory =
        category == allCategories || product.category == category;
    final matchesQuery =
        keyword.isEmpty ||
        product.name.toLowerCase().contains(keyword) ||
        product.category.toLowerCase().contains(keyword);
    return matchesCategory && matchesQuery;
  }).toList();
}

/// Jumlah produk per kategori, untuk ditampilkan di kartu kategori.
int categoryCount(List<Product> products, String category) =>
    category == allCategories
    ? products.length
    : products.where((product) => product.category == category).length;
