<?php

/**
 * Potongan yang dipakai bersama seluruh endpoint JSON di folder ini.
 * Halaman web di `public/` tidak memakai berkas ini — mereka tetap
 * mengandalkan session PHP seperti sebelumnya.
 */

require __DIR__ . '/../../app/config/connect.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
   http_response_code(204);
   exit;
}

function respond($data, $status = 200) {
   http_response_code($status);
   echo json_encode($data, JSON_UNESCAPED_SLASHES);
   exit;
}

function input_json() {
   $raw = file_get_contents('php://input');
   if ($raw === false || trim($raw) === '') return [];
   $data = json_decode($raw, true);
   return is_array($data) ? $data : [];
}

function sanitize_text($value) {
   return trim(strip_tags((string) $value));
}

/**
 * Method sebenarnya dari request. Klien yang tidak bisa mengirim PUT/DELETE
 * boleh memakai POST dengan field `_method`.
 */
function request_method() {
   $method = $_SERVER['REQUEST_METHOD'];
   if ($method === 'POST' && isset($_POST['_method'])) {
      return strtoupper($_POST['_method']);
   }
   return $method;
}

/**
 * URL penuh gambar di `public/assets/uploads/`, sama seperti yang dipakai
 * `products.php` supaya app menampilkan berkas yang sama.
 */
function image_url($image) {
   $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
   $host = $_SERVER['HTTP_HOST'] ?? 'localhost:8000';
   return $scheme . '://' . $host . '/assets/uploads/' . rawurlencode((string) $image);
}

/**
 * Bentuk JSON satu baris `users`. Kolom `password` sengaja tidak pernah ikut.
 */
function user_payload($row) {
   return [
      'id' => (int) $row['id'],
      'name' => $row['name'],
      'email' => $row['email'],
      'phone' => $row['number'],
      'address' => $row['address'] ?? '',
      'is_admin' => (int) $row['is_admin'] === 1,
   ];
}

/**
 * Memastikan `user_id` yang dikirim klien benar-benar ada di tabel `users`.
 * Ini bukan autentikasi — lihat catatan di README backend.
 */
function require_user($conn, $user_id) {
   $user_id = (int) $user_id;
   if ($user_id <= 0) {
      respond(['error' => 'user_id wajib diisi.'], 422);
   }
   $stmt = $conn->prepare('SELECT * FROM users WHERE id = ?');
   $stmt->execute([$user_id]);
   $row = $stmt->fetch(PDO::FETCH_ASSOC);
   if (!$row) {
      respond(['error' => 'Akun tidak ditemukan.'], 404);
   }
   return $row;
}
