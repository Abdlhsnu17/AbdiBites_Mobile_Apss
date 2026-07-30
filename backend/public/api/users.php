<?php

/**
 * Daftar akun untuk dasbor admin — padanan JSON dari
 * `public/admin/users_accounts.php`.
 *
 *    GET users.php?user_id=1     (user_id harus akun admin)
 *
 * Kolom `password` tidak pernah ikut dikirim.
 */

require __DIR__ . '/_bootstrap.php';

try {
   if (request_method() !== 'GET') {
      respond(['error' => 'Method tidak didukung.'], 405);
   }

   $user = require_user($conn, $_GET['user_id'] ?? 0);
   if ((int) $user['is_admin'] !== 1) {
      respond(['error' => 'Hanya admin yang boleh melihat daftar akun.'], 403);
   }

   $stmt = $conn->prepare('SELECT id, name, email, number, address, is_admin FROM users ORDER BY id');
   $stmt->execute();

   $users = [];
   while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
      $users[] = user_payload($row);
   }
   respond(['users' => $users]);
} catch (Throwable $error) {
   respond(['error' => $error->getMessage()], 500);
}
