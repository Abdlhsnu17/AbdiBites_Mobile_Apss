<?php

/**
 * Pesanan — cerminan tabel `orders`.
 *
 *    GET  orders.php?user_id=1              pesanan milik user tersebut
 *    GET  orders.php?user_id=1&scope=all    semua pesanan (khusus akun admin)
 *    POST orders.php  { user_id, name, phone, email, method, address }
 *                                           checkout: keranjang -> pesanan
 *    PUT  orders.php  { user_id, order_id, payment_status }   (khusus admin)
 *
 * `total_products` ditulis dengan format yang sama seperti `checkout.php`
 * versi web — "nama (harga x qty) - " — supaya satu pesanan terbaca benar di
 * app maupun di `public/orders.php` dan `public/admin/placed_orders.php`.
 */

require __DIR__ . '/_bootstrap.php';

/** Membalik format `total_products` menjadi daftar item. */
function parse_items($text) {
   $items = [];
   foreach (explode(' - ', (string) $text) as $chunk) {
      $chunk = trim($chunk);
      if ($chunk === '') continue;
      if (preg_match('/^(.*) \((\d+) x (\d+)\)$/', $chunk, $match)) {
         $items[] = [
            'name' => trim($match[1]),
            'price' => (int) $match[2],
            'quantity' => (int) $match[3],
         ];
      } else {
         // Baris lama yang formatnya lain tetap ditampilkan apa adanya.
         $items[] = ['name' => $chunk, 'price' => 0, 'quantity' => 1];
      }
   }
   return $items;
}

function order_payload($row) {
   return [
      'id' => (int) $row['id'],
      'user_id' => (int) $row['user_id'],
      'name' => $row['name'],
      'phone' => $row['number'],
      'email' => $row['email'],
      'method' => $row['method'],
      'address' => $row['address'],
      'items' => parse_items($row['total_products']),
      'total_price' => (int) $row['total_price'],
      'placed_on' => $row['placed_on'],
      'payment_status' => $row['payment_status'],
   ];
}

$method = request_method();
$data = $_POST ?: input_json();

try {
   $user_id = (int) ($_GET['user_id'] ?? $data['user_id'] ?? 0);
   $user = require_user($conn, $user_id);
   $user_id = (int) $user['id'];
   $is_admin = (int) $user['is_admin'] === 1;

   if ($method === 'GET') {
      $wants_all = ($_GET['scope'] ?? '') === 'all';
      if ($wants_all && !$is_admin) {
         respond(['error' => 'Hanya admin yang boleh melihat semua pesanan.'], 403);
      }

      if ($wants_all) {
         $stmt = $conn->prepare('SELECT * FROM orders ORDER BY id DESC');
         $stmt->execute();
      } else {
         $stmt = $conn->prepare('SELECT * FROM orders WHERE user_id = ? ORDER BY id DESC');
         $stmt->execute([$user_id]);
      }

      $orders = [];
      while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
         $orders[] = order_payload($row);
      }
      respond(['orders' => $orders]);
   }

   if ($method === 'POST') {
      $name = sanitize_text($data['name'] ?? '');
      $phone = sanitize_text($data['phone'] ?? '');
      $email = sanitize_text($data['email'] ?? '');
      $payment = sanitize_text($data['method'] ?? '');
      $address = sanitize_text($data['address'] ?? '');

      if ($name === '' || $phone === '' || $email === '' || $payment === '' || $address === '') {
         respond(['error' => 'Nama, nomor HP, email, metode bayar, dan alamat wajib diisi.'], 422);
      }

      $select_cart = $conn->prepare('SELECT name, price, quantity FROM cart WHERE user_id = ? ORDER BY id');
      $select_cart->execute([$user_id]);
      $lines = $select_cart->fetchAll(PDO::FETCH_ASSOC);
      if (!$lines) {
         respond(['error' => 'Keranjang masih kosong.'], 422);
      }

      $chunks = [];
      $total_price = 0;
      foreach ($lines as $line) {
         $chunks[] = $line['name'] . ' (' . (int) $line['price'] . ' x ' . (int) $line['quantity'] . ')';
         $total_price += (int) $line['price'] * (int) $line['quantity'];
      }
      $total_products = implode(' - ', $chunks) . ' - ';

      // Pesanan dan pengosongan keranjang harus jadi satu kesatuan: kalau
      // salah satunya gagal, keranjang user tidak boleh ikut hilang.
      $conn->beginTransaction();
      try {
         $insert = $conn->prepare(
            'INSERT INTO orders (user_id, name, number, email, method, address, total_products, total_price)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
         );
         $insert->execute([$user_id, $name, $phone, $email, $payment, $address, $total_products, $total_price]);
         $order_id = $conn->lastInsertId();

         $clear = $conn->prepare('DELETE FROM cart WHERE user_id = ?');
         $clear->execute([$user_id]);

         // Alamat terakhir ikut tersimpan supaya checkout berikutnya terisi.
         $save_address = $conn->prepare('UPDATE users SET address = ? WHERE id = ?');
         $save_address->execute([$address, $user_id]);

         $conn->commit();
      } catch (Throwable $error) {
         $conn->rollBack();
         throw $error;
      }

      $select = $conn->prepare('SELECT * FROM orders WHERE id = ?');
      $select->execute([$order_id]);
      respond(['order' => order_payload($select->fetch(PDO::FETCH_ASSOC))], 201);
   }

   if ($method === 'PUT' || $method === 'PATCH') {
      if (!$is_admin) {
         respond(['error' => 'Hanya admin yang boleh mengubah status pesanan.'], 403);
      }
      $order_id = (int) ($data['order_id'] ?? 0);
      $status = strtolower(sanitize_text($data['payment_status'] ?? ''));
      $allowed = ['pending', 'completed', 'cancelled'];
      if ($order_id <= 0 || !in_array($status, $allowed, true)) {
         respond(['error' => 'order_id dan payment_status (pending/completed/cancelled) wajib diisi.'], 422);
      }

      $update = $conn->prepare('UPDATE orders SET payment_status = ? WHERE id = ?');
      $update->execute([$status, $order_id]);

      $select = $conn->prepare('SELECT * FROM orders WHERE id = ?');
      $select->execute([$order_id]);
      $row = $select->fetch(PDO::FETCH_ASSOC);
      if (!$row) respond(['error' => 'Pesanan tidak ditemukan.'], 404);
      respond(['order' => order_payload($row)]);
   }

   respond(['error' => 'Method tidak didukung.'], 405);
} catch (Throwable $error) {
   respond(['error' => $error->getMessage()], 500);
}
