<?php
require_once 'config/database.php';
require_once 'helpers/response.php';
require_once 'helpers/jwt.php';

$data = json_decode(file_get_contents("php://input"), true);

$phone = trim($data['phone'] ?? '');
$pin   = trim($data['pin'] ?? '');

if (!$phone || !$pin) {
  jsonResponse(false, 'Phone and PIN required');
}

$stmt = $pdo->prepare("SELECT * FROM users WHERE phone=?");
$stmt->execute([$phone]);
$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user || !password_verify($pin, $user['password'])) {
  jsonResponse(false, 'Invalid login credentials');
}

$token = generateToken($user);

jsonResponse(true, 'Login successful', [
  'token' => $token
]);
