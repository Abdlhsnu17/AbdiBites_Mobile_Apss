import 'dart:convert';
import 'dart:io';

/// Pembungkus HTTP untuk seluruh endpoint JSON di `backend/public/api/`.
class ApiClient {
  const ApiClient._();

  static final _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 5);

  static Future<Map<String, dynamic>> send(
    String method,
    Uri uri, {
    Map<String, dynamic>? body,
  }) async {
    final HttpClientRequest request;
    try {
      request = await _client.openUrl(method, uri);
    } on SocketException {
      throw const ApiException('Tidak bisa terhubung ke server.', 0);
    }

    request.headers.contentType = ContentType.json;
    request.headers.set(HttpHeaders.acceptHeader, ContentType.json.mimeType);
    if (body != null) {
      request.write(jsonEncode(body));
    }

    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();

    Map<String, dynamic> decoded;
    try {
      decoded = text.trim().isEmpty
          ? <String, dynamic>{}
          : jsonDecode(text) as Map<String, dynamic>;
    } on FormatException {
      // Error PHP yang bocor sebagai HTML tidak boleh muncul mentah di UI.
      throw ApiException('Balasan server tidak valid.', response.statusCode);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['error'] as String? ?? 'Request API gagal.';
      throw ApiException(message, response.statusCode);
    }
    return decoded;
  }
}

class ApiException implements Exception {
  const ApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}
