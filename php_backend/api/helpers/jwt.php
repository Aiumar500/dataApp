<?php
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

require_once __DIR__ . '/../config/app.php';

function generateToken($user) {
  $payload = [
    'id' => $user['id'],
    'phone' => $user['phone'],
    'exp' => time() + (60 * 60 * 24 * 7)
  ];
  return JWT::encode($payload, JWT_SECRET, 'HS256');
}
