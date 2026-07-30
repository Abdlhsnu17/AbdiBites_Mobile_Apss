<?php

/**
 * Login, daftar, dan ubah profil untuk app mobile.
 *
 *    POST   auth.php?action=login     { email, password }
 *    POST   auth.php?action=register  { name, email, phone, password, confirm_password }
 *    PUT    auth.php?action=profile   { user_id, name, email, phone, address }
 *
 * Password di-hash sha1 supaya akun yang sama tetap bisa dipakai login di
 * website (`public/login.php`) maupun di app.
 */

require __DIR__ . '/_bootstrap.php';

$action = strtolower($_GET['action'] ?? '');
$method = request_method();
$data = $_POST ?: input_json();

try {
   if ($action === 'login' && $method === 'POST') {
      $email = strtolower(sanitize_text($data['email'] ?? ''));
      $password = (string) ($data['password'] ?? '');

      if ($email === '' || $password === '') {
         respond(['error' => 'Email dan password wajib diisi.'], 422);
      }

      $stmt = $conn->prepare('SELECT * FROM users WHERE email = ?');
      $stmt->execute([$email]);
      $row = $stmt->fetch(PDO::FETCH_ASSOC);
      if (!$row) {
         respond(['error' => 'Email atau password salah.'], 401);
      }

      $stored = (string) $row['password'];
      if ($stored === sha1($password)) {
         respond(['user' => user_payload($row)]);
      }

      // Sebagian baris `users` di database ini terisi lewat phpMyAdmin, jadi
      // passwordnya masih teks biasa. Terima sekali, lalu langsung ubah ke
      // sha1 supaya baris itu ikut standar `register.php`.
      if ($stored === $password) {
         $upgrade = $conn->prepare('UPDATE users SET password = ? WHERE id = ?');
         $upgrade->execute([sha1($password), $row['id']]);
         respond(['user' => user_payload($row)]);
      }

      respond(['error' => 'Email atau password salah.'], 401);
   }

   if ($action === 'register' && $method === 'POST') {
      $name = sanitize_text($data['name'] ?? '');
      $email = strtolower(sanitize_text($data['email'] ?? ''));
      $phone = sanitize_text($data['phone'] ?? '');
      $password = (string) ($data['password'] ?? '');
      $confirm = (string) ($data['confirm_password'] ?? '');

      if ($name === '' || $email === '' || $phone === '' || $password === '') {
         respond(['error' => 'Nama, email, nomor HP, dan password wajib diisi.'], 422);
      }
      if ($password !== $confirm) {
         respond(['error' => 'Konfirmasi password tidak sama.'], 422);
      }

      $exists = $conn->prepare('SELECT id FROM users WHERE email = ?');
      $exists->execute([$email]);
      if ($exists->fetch(PDO::FETCH_ASSOC)) {
         respond(['error' => 'Email sudah terdaftar.'], 409);
      }

      $insert = $conn->prepare('INSERT INTO users (name, email, number, password, address) VALUES (?, ?, ?, ?, ?)');
      $insert->execute([$name, $email, $phone, sha1($password), '']);

      $select = $conn->prepare('SELECT * FROM users WHERE id = ?');
      $select->execute([$conn->lastInsertId()]);
      respond(['user' => user_payload($select->fetch(PDO::FETCH_ASSOC))], 201);
   }

   if ($action === 'profile' && ($method === 'PUT' || $method === 'PATCH')) {
      $user = require_user($conn, $data['user_id'] ?? 0);
      $name = sanitize_text($data['name'] ?? '');
      $email = strtolower(sanitize_text($data['email'] ?? ''));
      $phone = sanitize_text($data['phone'] ?? '');
      $address = sanitize_text($data['address'] ?? '');

      if ($name === '' || $email === '' || $phone === '') {
         respond(['error' => 'Nama, email, dan nomor HP wajib diisi.'], 422);
      }

      $taken = $conn->prepare('SELECT id FROM users WHERE email = ? AND id <> ?');
      $taken->execute([$email, $user['id']]);
      if ($taken->fetch(PDO::FETCH_ASSOC)) {
         respond(['error' => 'Email sudah dipakai akun lain.'], 409);
      }

      $update = $conn->prepare('UPDATE users SET name = ?, email = ?, number = ?, address = ? WHERE id = ?');
      $update->execute([$name, $email, $phone, $address, $user['id']]);

      $select = $conn->prepare('SELECT * FROM users WHERE id = ?');
      $select->execute([$user['id']]);
      respond(['user' => user_payload($select->fetch(PDO::FETCH_ASSOC))]);
   }

   respond(['error' => 'Action tidak dikenal.'], 404);
} catch (Throwable $error) {
   respond(['error' => $error->getMessage()], 500);
}
