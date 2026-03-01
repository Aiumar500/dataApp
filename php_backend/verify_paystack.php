<?php
// verify_paystack.php
// Body JSON: { "reference": "<paystack_reference>" }
// Verifies via Paystack verify endpoint, credits wallet once (idempotent).

require __DIR__ . '/db.php';
$config = require __DIR__ . '/config.php';
require __DIR__ . '/utils/functions.php';
header('Content-Type: application/json');

$body = json_decode(file_get_contents('php://input'), true);
$reference = $body['reference'] ?? null;
if (!$reference) { http_response_code(400); echo json_encode(['status'=>false,'error'=>'reference required']); exit; }

try {
  // Call Paystack verify
  $ch = curl_init();
  curl_setopt($ch, CURLOPT_URL, $config['paystack']['verify_url'] . urlencode($reference));
  curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
  curl_setopt($ch, CURLOPT_HTTPHEADER, ['Authorization: Bearer ' . $config['paystack']['secret']]);
  $resp = curl_exec($ch);
  $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
  curl_close($ch);

  if ($httpCode !== 200) {
    http_response_code(502);
    echo json_encode(['status'=>false,'error'=>'paystack verify failed', 'raw'=>$resp]);
    exit;
  }

  $data = json_decode($resp, true);
  if (!($data['status'] ?? false)) {
    http_response_code(400);
    echo json_encode(['status'=>false,'error'=>'transaction not successful','raw'=>$data]);
    exit;
  }

  $psData = $data['data'];
  if (($psData['status'] ?? '') !== 'success') {
    // mark funding_history as failed (if present)
    $stmt = $pdo->prepare("UPDATE funding_history SET status = 'failed', meta = ? WHERE reference = ?");
    $stmt->execute([json_encode($psData), $reference]);
    http_response_code(400);
    echo json_encode(['status'=>false,'message'=>'Paystack status not success','paystack'=>$psData]);
    exit;
  }

  // metadata should contain user_id and history_id (we set it earlier)
  $meta = $psData['metadata'] ?? [];
  $userId = isset($meta['user_id']) ? intval($meta['user_id']) : null;
  $historyId = isset($meta['history_id']) ? intval($meta['history_id']) : null;
  $amount = floatval(($psData['amount'] ?? 0) / 100.0);
  $txRef = $psData['reference'];

  // Idempotency check: has this reference been processed?
  $check = $pdo->prepare("SELECT status FROM funding_history WHERE reference = ? LIMIT 1");
  $check->execute([$txRef]);
  $fh = $check->fetch();

  if ($fh && $fh['status'] === 'success') {
    echo json_encode(['status'=>true,'message'=>'Already processed']);
    exit;
  }

  $pdo->beginTransaction();

  // Update funding_history: set to success
  $upd = $pdo->prepare("UPDATE funding_history SET status = 'success', amount = ?, currency = ?, meta = ?, updated_at = NOW() WHERE reference = ?");
  $upd->execute([$amount, $psData['currency'] ?? 'NGN', json_encode($psData), $txRef]);

  if ($userId === null) { $pdo->rollBack(); http_response_code(500); echo json_encode(['status'=>false,'error'=>'metadata.user_id missing']); exit; }

  // Ensure wallet row exists
  $stmt = $pdo->prepare("SELECT id, wallet FROM users WHERE id = ? LIMIT 1");
  $stmt->execute([$userId]);
  $u = $stmt->fetch();

  if (!$u) { $pdo->rollBack(); http_response_code(500); echo json_encode(['status'=>false,'error'=>'user not found']); exit; }

  // Credit wallet
  $newBalance = floatval($u['wallet']) + $amount;
  $credit = $pdo->prepare("UPDATE users SET wallet = ? WHERE id = ?");
  $credit->execute([$newBalance, $userId]);

  // Insert transaction
  $ins = $pdo->prepare("INSERT INTO transactions (user_id, type, amount, details, created_at) VALUES (?, 'fund', ?, ?, NOW())");
  $ins->execute([$userId, $amount, json_encode(['reference'=>$txRef, 'paystack'=>$psData])]);

  $pdo->commit();

  // Optionally update Firebase and send FCM (helpers)
  if (function_exists('updateFirebaseBalance')) updateFirebaseBalance($userId, $newBalance);
  if (function_exists('sendFcmNotification')) sendFcmNotification($userId, 'Wallet funded', 'Your wallet has been credited with ₦' . number_format($amount,2));

  echo json_encode(['status'=>true,'message'=>'Wallet credited','new_balance'=>$newBalance]);
  exit;

} catch (Exception $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  http_response_code(500);
  echo json_encode(['status'=>false,'error'=>$e->getMessage()]);
  exit;
}
