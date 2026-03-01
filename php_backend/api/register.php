<?php
require_once 'config/database.php';
require_once 'helpers/response.php';
require_once 'helpers/virtual_account.php';
require_once 'helpers/jwt.php';

$data = json_decode(file_get_contents("php://input"), true);

$name  = trim($data['name'] ?? '');
$phone = trim($data['phone'] ?? '');
$email = trim($data['email'] ?? '');
$pin   = trim($data['pin'] ?? '');

if (!$name || !$phone || !$pin) {
  jsonResponse(false, 'All fields are required');
}

$hashedPin = password_hash($pin, PASSWORD_BCRYPT);

// Check if user exists
$stmt = $pdo->prepare("SELECT id FROM users WHERE phone=?");
$stmt->execute([$phone]);
if ($stmt->rowCount()) {
  jsonResponse(false, 'User already exists');
}

// Create virtual account
$va = createVirtualAccount($phone);

// Insert user
$stmt = $pdo->prepare("
  INSERT INTO users (name, phone, email, password, virtual_account_number, virtual_account_bank)
  VALUES (?, ?, ?, ?, ?, ?)
");
$stmt->execute([$name, $phone, $email, $hashedPin, $va['account_number'], $va['bank']]);

$userId = $pdo->lastInsertId();

// Create wallet
$pdo->prepare("INSERT INTO wallets (user_id) VALUES (?)")->execute([$userId]);

$user = [
  'id' => $userId,
  'name' => $name,
  'phone' => $phone,
];

$token = generateToken($user);

jsonResponse(true, 'Registration successful', [
  'token' => $token,
  'virtual_account' => $va
]);
