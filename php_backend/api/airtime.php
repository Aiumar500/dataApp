<?php
// backend/api/airtime.php
require_once __DIR__.'/db.php';
require_once __DIR__.'/jwt.php';
require_once __DIR__.'/commission.php';
require_once __DIR__.'/wallet_util.php';
require_once __DIR__.'/log_tx.php';
$config = require __DIR__.'/config.php';

$user = require_auth();
$input = json_decode(file_get_contents('php://input'), true);
$network = $input['network'] ?? null;
$phone = $input['phone'] ?? null;
$amount = floatval($input['amount'] ?? 0);

if (!$network || !$phone || $amount <= 0) { echo json_encode(['status'=>'error','message'=>'missing fields']); exit; }

$info = apply_commission('airtime', $amount);
$userPays = $info['user_amount'];

$wd = deduct_wallet($user['id'], $userPays);
if (!$wd['status']) { echo json_encode(['status'=>'error','message'=>$wd['message']]); exit; }

$payload = ['network'=>$network,'phone'=>$phone,'amount'=>$amount,'request_id'=>'REQ'.uniqid()];

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $config['ebills']['base_url'].'airtime');
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Authorization: '.$config['ebills']['api_key'],'Content-Type: application/json']);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
$res = curl_exec($ch);
curl_close($ch);

log_tx($user['id'], 'airtime', $userPays, 'pending', $res);
echo $res;
