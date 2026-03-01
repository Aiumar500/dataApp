<?php
require_once '../config/db.php';
require_once '../middleware/auth.php';

$user = authUser();
$amount = floatval($_POST['amount']);
$email = $user['email'];

$reference = 'PS_' . time() . rand(1000,9999);

// Insert pending funding
$stmt = $pdo->prepare("
  INSERT INTO funding_history (user_id, reference, amount, status)
  VALUES (?, ?, ?, 'pending')
");
$stmt->execute([$user['id'], $reference, $amount]);

$paystackData = [
  'email' => $email,
  'amount' => $amount * 100,
  'reference' => $reference,
  'callback_url' => 'https://yourdomain.com/api/verify_paystack.php',
  'metadata' => [
    'user_id' => $user['id']
  ]
];

$ch = curl_init("https://api.paystack.co/transaction/initialize");
curl_setopt_array($ch, [
  CURLOPT_HTTPHEADER => [
    "Authorization: Bearer YOUR_SECRET_KEY",
    "Content-Type: application/json"
  ],
  CURLOPT_RETURNTRANSFER => true,
  CURLOPT_POST => true,
  CURLOPT_POSTFIELDS => json_encode($paystackData)
]);

$response = json_decode(curl_exec($ch), true);

echo json_encode([
  'status' => true,
  'authorization_url' => $response['data']['authorization_url']
]);
$pdo->beginTransaction();

// Mark funding successful
$pdo->prepare("
  UPDATE funding_history
  SET status='success'
  WHERE reference=?
")->execute([$txRef]);

// Credit wallet
$pdo->prepare("
  UPDATE users
  SET balance = balance + ?
  WHERE id=?
")->execute([$amount, $userId]);

$pdo->commit();
