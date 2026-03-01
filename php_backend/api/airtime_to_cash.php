<?php
// backend/api/airtime_to_cash.php
require_once __DIR__.'/db.php';
require_once __DIR__.'/jwt.php';

$user = require_auth();
$input = json_decode(file_get_contents('php://input'), true);
$network = $input['network'] ?? null;
$amount = floatval($input['amount'] ?? 0);
$sender = $input['phone'] ?? null;
if (!$network || !$amount || !$sender) { echo json_encode(['status'=>'error','message'=>'missing']); exit; }

$stmt = $pdo->prepare("INSERT INTO airtime_to_cash (user_id, network, amount, sender_phone, status) VALUES (?, ?, ?, ?, 'pending')");
$stmt->execute([$user['id'], $network, $amount, $sender]);

echo json_encode(['status'=>'success','message'=>'ATC submitted']);
