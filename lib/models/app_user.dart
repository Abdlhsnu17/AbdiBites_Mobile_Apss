/// Akun yang sedang masuk — cerminan tabel `users` di
/// `backend/database/schema.sql`. Kolom `password` tidak pernah ikut dikirim
/// server, jadi tidak ada padanannya di sini.
class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address = '',
    this.isAdmin = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      isAdmin: json['is_admin'] as bool? ?? false,
    );
  }

  final int id;
  String name;
  String email;
  String phone;
  String address;
  final bool isAdmin;

  /// Huruf awal nama, untuk avatar.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get roleLabel => isAdmin ? 'Administrator' : 'Pelanggan';

  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    this.name = name ?? this.name;
    this.email = email ?? this.email;
    this.phone = phone ?? this.phone;
    this.address = address ?? this.address;
    return this;
  }
}
