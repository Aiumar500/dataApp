<?php
// backend/api/wallet_fund.php
require_once __DIR__.'/db.php';
require_once __DIR__.'/jwt.php';
$user = require_auth();
$data = json_decode(file_get_contents('php://input'), true);
$amount = floatval($data['amount'] ?? 0);
if ($amount <= 0) { echo json_encode(['status'=>'error','message'=>'invalid amount']); exit; }

// Normally you integrate Paystack/Flutterwave here. For now return a mock url.
$reference = 'pay_'.uniqid();
$auth_url = "https://payments.example.com/authorize?ref=$reference&amount=$amount";
echo json_encode(['status'=>'success','authorization_url'=>$auth_url,'reference'=>$reference]);
