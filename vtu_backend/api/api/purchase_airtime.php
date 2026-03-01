<?php
require __DIR__ . '/../ebills_client.php';
require __DIR__ . '/../db.php';
require __DIR__ . '/../utils/functions.php';
header('Content-Type: application/json');

$input = json_decode(file_get_contents('php://input'), true);
$request_id = $input['request_id'] ?? null;
$phone = $input['phone'] ?? null;
$service_id = $input['service_id'] ?? null;
$amount = floatval($input['amount'] ?? 0);

if (!$request_id || !$phone || !$service_id || $amount <= 0) {
  http_response_code(400); echo json_encode(['code'=>'missing_fields','message'=>'request_id, phone, service_id and amount required']); exit;
}

// check duplicate request_id
$stmt = $pdo->prepare("SELECT COUNT(*) cnt FROM transactions WHERE details LIKE ?");
$stmt->execute(["%\"request_id\":\"$request_id\"%"]);
$c = intval($stmt->fetchColumn());
if ($c > 0) { http_response_code(409); echo json_encode(['code'=>'duplicate_request_id','message'=>'Request ID already exists']); exit; }

// Build payload for eBills
$payload = ['request_id'=>$request_id, 'phone'=>$phone, 'service_id'=>$service_id, 'amount'=>$amount];

try {
  $resp = ebills_request('POST', 'airtime', $payload);
  // Record initial transaction status depending on response
  if ($resp['status_code'] >= 200 && $resp['status_code'] < 300) {
    // save transaction (processing)
    $stmt = $pdo->prepare("INSERT INTO transactions (user_id, type, amount, details) VALUES (?, 'airtime', ?, ?)");
    $stmt->execute([intval($input['user_id'] ?? 0), $amount, json_encode(['request_id'=>$request_id,'provider_response'=>$resp['body']])]);
    echo json_encode($resp['body']);
  } else {
    http_response_code(502);
    echo json_encode(['code'=>'order_failed','message'=>'eBills API returned error','raw'=>$resp]);
  }
} catch (Exception $e) {
  http_response_code(500); echo json_encode(['error'=>$e->getMessage()]);
}
