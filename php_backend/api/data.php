<?php
// backend/api/data.php
require_once __DIR__.'/db.php';
require_once __DIR__.'/jwt.php';
require_once __DIR__.'/commission.php';
require_once __DIR__.'/wallet_util.php';
require_once __DIR__.'/log_tx.php';
$config = require __DIR__.'/config.php';

$user = require_auth();
$input = json_decode(file_get_contents('php://input'), true);
$service = $input['network'] ?? $input['service_id'] ?? null; // flexible keys
$plan = $input['plan'] ?? $input['variation_id'] ?? null;
$phone = $input['phone'] ?? null;
$amount = floatval($input['amount'] ?? 0);

if (!$service || !$plan || !$phone) { echo json_encode(['status'=>'error','message'=>'missing fields']); exit; }

// If amount not provided, fetch variation from EBILLS or set default
if ($amount <= 0) {
  // Optional: call provider to get price. For now fail
  echo json_encode(['status'=>'error','message'=>'amount required']); exit;
}

// commission & wallet deduction
$info = apply_commission('data', $amount);
$userPays = $info['user_amount'];

$wd = deduct_wallet($user['id'], $userPays);
if (!$wd['status']) { echo json_encode(['status'=>'error','message'=>$wd['message']]); exit; }

// Prepare provider payload and call EBILLS
$payload = [
  'service' => $service,
  'variation' => $plan,
  'phone' => $phone,
  'amount' => $amount,
  'request_id' => 'REQ'.uniqid()
];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $config['ebills']['base_url'].'data');
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
  'Authorization: '.$config['ebills']['api_key'],
  'Content-Type: application/json'
]);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
$res = curl_exec($ch);
curl_close($ch);

// log
log_tx($user['id'], 'data', $userPays, 'pending', $res);

echo $res;
