<?php

/**
 * Keranjang milik satu user — cerminan tabel `cart`.
 *
 *    GET    cart.php?user_id=1
 *    POST   cart.php            { user_id, pid, quantity }  tambah / naikkan qty
 *    PUT    cart.php            { user_id, pid, quantity }  set qty, 0 = hapus
 *    DELETE cart.php?user_id=1&pid=3                        hapus satu baris
 *    DELETE cart.php?user_id=1                              kosongkan keranjang
 *
 * Nama, harga, dan gambar disalin dari `products` saat baris dibuat, sama
 * seperti `app/actions/add_cart.php` di sisi web.
 */

require __DIR__ . '/_bootstrap.php';

function cart_lines($conn, $user_id) {
   $stmt = $conn->prepare('SELECT pid, name, price, quantity, image FROM cart WHERE user_id = ? ORDER BY id');
   $stmt->execute([$user_id]);
   $lines = [];
   while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
      $lines[] = [
         'pid' => (int) $row['pid'],
         'name' => $row['name'],
         'price' => (int) $row['price'],
         'quantity' => (int) $row['quantity'],
         'image' => $row['image'],
         'image_url' => image_url($row['image']),
      ];
   }
   return $lines;
}

$method = request_method();
$data = $_POST ?: input_json();

try {
   $user_id = (int) ($_GET['user_id'] ?? $data['user_id'] ?? 0);
   $user = require_user($conn, $user_id);
   $user_id = (int) $user['id'];

   if ($method === 'GET') {
      respond(['lines' => cart_lines($conn, $user_id)]);
   }

   if ($method === 'POST') {
      $pid = (int) ($data['pid'] ?? 0);
      $quantity = max(1, (int) ($data['quantity'] ?? 1));

      $product = $conn->prepare('SELECT id, name, price, image FROM products WHERE id = ?');
      $product->execute([$pid]);
      $row = $product->fetch(PDO::FETCH_ASSOC);
      if (!$row) respond(['error' => 'Produk tidak ditemukan.'], 404);

      // Kunci unik (user_id, pid) membuat produk yang sama menambah qty,
      // bukan membuat baris kedua.
      $insert = $conn->prepare(
         'INSERT INTO cart (user_id, pid, name, price, quantity, image) VALUES (?, ?, ?, ?, ?, ?)
          ON DUPLICATE KEY UPDATE quantity = LEAST(quantity + VALUES(quantity), 99)'
      );
      $insert->execute([$user_id, $pid, $row['name'], (int) $row['price'], $quantity, $row['image']]);

      respond(['lines' => cart_lines($conn, $user_id)], 201);
   }

   if ($method === 'PUT' || $method === 'PATCH') {
      $pid = (int) ($data['pid'] ?? 0);
      $quantity = (int) ($data['quantity'] ?? 0);
      if ($pid <= 0) respond(['error' => 'pid wajib diisi.'], 422);

      if ($quantity <= 0) {
         $delete = $conn->prepare('DELETE FROM cart WHERE user_id = ? AND pid = ?');
         $delete->execute([$user_id, $pid]);
      } else {
         $update = $conn->prepare('UPDATE cart SET quantity = ? WHERE user_id = ? AND pid = ?');
         $update->execute([min($quantity, 99), $user_id, $pid]);
      }
      respond(['lines' => cart_lines($conn, $user_id)]);
   }

   if ($method === 'DELETE') {
      $pid = (int) ($_GET['pid'] ?? $data['pid'] ?? 0);
      if ($pid > 0) {
         $delete = $conn->prepare('DELETE FROM cart WHERE user_id = ? AND pid = ?');
         $delete->execute([$user_id, $pid]);
      } else {
         $delete = $conn->prepare('DELETE FROM cart WHERE user_id = ?');
         $delete->execute([$user_id]);
      }
      respond(['lines' => cart_lines($conn, $user_id)]);
   }

   respond(['error' => 'Method tidak didukung.'], 405);
} catch (Throwable $error) {
   respond(['error' => $error->getMessage()], 500);
}
