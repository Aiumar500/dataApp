<?php
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

require_once __DIR__ . '/../config/app.php';

function authenticate() {
  $headers = getallheaders();
  if (!isset($headers['Authorization'])) {
    jsonResponse(false, 'Unauthorized');
  }

  $token = str_replace('Bearer ', '', $headers['Authorization']);

  try {
    return JWT::decode($token, new Key(JWT_SECRET, 'HS256'));
  } catch (Exception $e) {
    jsonResponse(false, 'Invalid token');
  }
}
