<?php

require __DIR__ . '/../../app/config/connect.php';

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
   http_response_code(204);
   exit;
}

$upload_dir = __DIR__ . '/../assets/uploads/';
$upload_url_path = '/assets/uploads/';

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

function product_payload($row, $upload_url_path) {
   $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
   $host = $_SERVER['HTTP_HOST'] ?? 'localhost:8000';
   return [
      'id' => (int) $row['id'],
      'name' => $row['name'],
      'category' => $row['category'],
      'price' => (int) $row['price'],
      'image' => $row['image'],
      'image_url' => $scheme . '://' . $host . $upload_url_path . rawurlencode($row['image']),
   ];
}

function sanitize_text($value) {
   return trim(strip_tags((string) $value));
}

function uploaded_image_name($upload_dir) {
   if (empty($_FILES['image']['name'])) return null;
   if ($_FILES['image']['error'] !== UPLOAD_ERR_OK) {
      respond(['error' => 'Upload gambar gagal.'], 422);
   }
   if ($_FILES['image']['size'] > 2000000) {
      respond(['error' => 'Ukuran gambar maksimal 2 MB.'], 422);
   }

   $original = basename($_FILES['image']['name']);
   $extension = strtolower(pathinfo($original, PATHINFO_EXTENSION));
   $allowed = ['jpg', 'jpeg', 'png', 'webp'];
   if (!in_array($extension, $allowed, true)) {
      respond(['error' => 'Format gambar harus jpg, jpeg, png, atau webp.'], 422);
   }

   $safe_name = preg_replace('/[^A-Za-z0-9._ -]/', '_', $original);
   $target = $upload_dir . $safe_name;
   if (!move_uploaded_file($_FILES['image']['tmp_name'], $target)) {
      respond(['error' => 'Gambar tidak bisa disimpan.'], 500);
   }
   return $safe_name;
}

$method = $_SERVER['REQUEST_METHOD'];
if ($method === 'POST' && isset($_POST['_method'])) {
   $method = strtoupper($_POST['_method']);
}

try {
   if ($method === 'GET') {
      $stmt = $conn->prepare('SELECT id, name, category, price, image FROM products ORDER BY id');
      $stmt->execute();
      $products = [];
      while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
         $products[] = product_payload($row, $upload_url_path);
      }
      respond(['products' => $products]);
   }

   if ($method === 'POST') {
      $data = $_POST ?: input_json();
      $name = sanitize_text($data['name'] ?? '');
      $category = sanitize_text($data['category'] ?? '');
      $price = (int) ($data['price'] ?? 0);
      $image = uploaded_image_name($upload_dir) ?? sanitize_text($data['image'] ?? '');

      if ($name === '' || $category === '' || $price <= 0 || $image === '') {
         respond(['error' => 'Nama, kategori, harga, dan gambar wajib diisi.'], 422);
      }

      $stmt = $conn->prepare('INSERT INTO products (name, category, price, image) VALUES (?, ?, ?, ?)');
      $stmt->execute([$name, $category, $price, $image]);

      $select = $conn->prepare('SELECT id, name, category, price, image FROM products WHERE id = ?');
      $select->execute([$conn->lastInsertId()]);
      respond(['product' => product_payload($select->fetch(PDO::FETCH_ASSOC), $upload_url_path)], 201);
   }

   if ($method === 'PUT' || $method === 'PATCH') {
      $data = $_POST ?: input_json();
      $id = (int) ($_GET['id'] ?? $data['id'] ?? 0);
      $name = sanitize_text($data['name'] ?? '');
      $category = sanitize_text($data['category'] ?? '');
      $price = (int) ($data['price'] ?? 0);
      $image = uploaded_image_name($upload_dir) ?? sanitize_text($data['image'] ?? '');

      if ($id <= 0 || $name === '' || $category === '' || $price <= 0 || $image === '') {
         respond(['error' => 'ID, nama, kategori, harga, dan gambar wajib diisi.'], 422);
      }

      $stmt = $conn->prepare('UPDATE products SET name = ?, category = ?, price = ?, image = ? WHERE id = ?');
      $stmt->execute([$name, $category, $price, $image, $id]);

      $select = $conn->prepare('SELECT id, name, category, price, image FROM products WHERE id = ?');
      $select->execute([$id]);
      $row = $select->fetch(PDO::FETCH_ASSOC);
      if (!$row) respond(['error' => 'Produk tidak ditemukan.'], 404);
      respond(['product' => product_payload($row, $upload_url_path)]);
   }

   if ($method === 'DELETE') {
      $data = input_json();
      $id = (int) ($_GET['id'] ?? $data['id'] ?? 0);
      if ($id <= 0) respond(['error' => 'ID produk wajib diisi.'], 422);

      $select = $conn->prepare('SELECT image FROM products WHERE id = ?');
      $select->execute([$id]);
      $row = $select->fetch(PDO::FETCH_ASSOC);
      if (!$row) respond(['error' => 'Produk tidak ditemukan.'], 404);

      $delete = $conn->prepare('DELETE FROM products WHERE id = ?');
      $delete->execute([$id]);

      $path = $upload_dir . $row['image'];
      if (is_file($path)) unlink($path);
      respond(['deleted' => true]);
   }

   respond(['error' => 'Method tidak didukung.'], 405);
} catch (Throwable $error) {
   respond(['error' => $error->getMessage()], 500);
}

