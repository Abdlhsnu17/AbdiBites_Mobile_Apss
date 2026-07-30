import '../config/api_config.dart';
import '../models/app_user.dart';
import 'api_client.dart';

/// Login, daftar, dan ubah profil lewat tabel `users` di MySQL.
class AuthApi {
  const AuthApi._();

  static Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.send(
      'POST',
      ApiConfig.authUri('login'),
      body: {'email': email.trim(), 'password': password},
    );
    return AppUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  static Future<AppUser> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await ApiClient.send(
      'POST',
      ApiConfig.authUri('register'),
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'confirm_password': confirmPassword,
      },
    );
    return AppUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  /// Daftar seluruh akun — hanya dilayani kalau [userId] milik admin.
  static Future<List<AppUser>> fetchUsers(int userId) async {
    final response = await ApiClient.send(
      'GET',
      ApiConfig.usersUri({'user_id': '$userId'}),
    );
    final users = response['users'] as List<dynamic>;
    return users
        .map((item) => AppUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<AppUser> updateProfile({
    required int userId,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final response = await ApiClient.send(
      'PUT',
      ApiConfig.authUri('profile'),
      body: {
        'user_id': userId,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
      },
    );
    return AppUser.fromJson(response['user'] as Map<String, dynamic>);
  }
}
