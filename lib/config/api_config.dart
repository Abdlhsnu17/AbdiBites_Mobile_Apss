class ApiConfig {
  const ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'ABDI_API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  /// URL satu endpoint JSON di `backend/public/api/`.
  static Uri uri(String file, [Map<String, String>? query]) {
    return Uri.parse('$baseUrl/api/$file').replace(queryParameters: query);
  }

  static Uri productsUri([Map<String, String>? query]) =>
      uri('products.php', query);

  static Uri authUri(String action) => uri('auth.php', {'action': action});

  static Uri cartUri([Map<String, String>? query]) => uri('cart.php', query);

  static Uri ordersUri([Map<String, String>? query]) => uri('orders.php', query);

  static Uri usersUri([Map<String, String>? query]) => uri('users.php', query);
}
