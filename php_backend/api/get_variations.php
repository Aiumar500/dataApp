<?php
// backend/api/get_variations.php
require_once __DIR__.'/db.php';
$config = require __DIR__.'/config.php';

$input = json_decode(file_get_contents('php://input'), true);
$service_id = $input['service_id'] ?? '';

if (!$service_id) { echo json_encode(['status'=>'error','message'=>'service_id required']); exit; }

// call EBILLS provider (example)
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $config['ebills']['base_url'].'variations?service_id='.urlencode($service_id));
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
  'Authorization: '.$config['ebills']['api_key'],
  'Content-Type: application/json'
]);
$res = curl_exec($ch);
if ($res === false) {
  echo json_encode(['status'=>'error','message'=>'provider error']);
  exit;
}
curl_close($ch);

// echo provider response as-is (expected JSON)
echo $res;
