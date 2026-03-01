<?php
// ebills_webhook.php
// Expects eBills to POST JSON and include header X-Signature (HMAC-SHA256 of raw JSON using user_pin)
$config = require __DIR__ . '/../config.php';
$raw = file_get_contents('php://input');
$payload = json_decode($raw, true);
$received_sig = $_SERVER['HTTP_X_SIGNATURE'] ?? '';

if (!$received_sig) {
  http_response_code(400); echo json_encode(['status'=>'error','message'=>'signature missing']); exit;
}

$user_pin = $config['ebills']['user_pin'] ?? '';
if (!$user_pin) { http_response_code(500); echo json_encode(['status'=>'error','message'=>'server misconfigured']); exit; }

$computed = hash_hmac('sha256', $raw, $user_pin);

if (!hash_equals($computed, $received_sig)) {
  http_response_code(403); echo json_encode(['status'=>'error','message'=>'invalid signature']); exit;
}

// signature valid -> process
require __DIR__ . '/../db.php';
require __DIR__ . '/../utils/functions.php';
file_put_contents(__DIR__ . '/../logs/ebills_webhook.log', date('c') . " " . print_r($payload, true) . PHP_EOL, FILE_APPEND);

// Common webhook fields (per doc): status, request_id, order_id, amount, service, metadata...
$status = $payload['status'] ?? '';
$request_id = $payload['request_id'] ?? null;
$order_id = $payload['order_id'] ?? null;
$amount = isset($payload['amount']) ? floatval($payload['amount']) : null;

// Idempotency: check if we've already processed this webhook for this request_id and status
$chk = $pdo->prepare("SELECT id, details FROM transactions WHERE details LIKE ? LIMIT 1");
$chk->execute(["%\"request_id\":\"$request_id\"%"]);
$existing = $chk->fetch();

try {
  if ($status === 'completed-api' || $status === 'completed') {
    // Mark or insert transaction as completed
    if ($existing) {
      // Update details JSON to mark status completed
      $update = $pdo->prepare("UPDATE transactions SET details = JSON_SET(COALESCE(details, '{}'), '$.status', 'completed', '$.order_id', ?) WHERE id = ?");
      $update->execute([$order_id, $existing['id']]);
    } else {
      // Insert transaction (unknown user mapping) - best effort: attempt to find user via funding_history / metadata if present
      $userId = 0;
      if (!empty($payload['metadata']['user_id'])) $userId = intval($payload['metadata']['user_id']);
      $ins = $pdo->prepare("INSERT INTO transactions (user_id, type, amount, details, created_at) VALUES (?, ?, ?, ?, NOW())");
      $ins->execute([$userId, $payload['service'] ?? 'external', $amount ?? 0, json_encode($payload)]);
    }
    http_response_code(200);
    echo json_encode(['status'=>'ok','message'=>'completed processed']);
    exit;
  }

  if ($status === 'refunded' || $status === 'failed' || $status === 'reversed') {
    // Refund => locate original transaction and refund wallet if not already refunded
    // Find transaction that contains request_id
    $tstmt = $pdo->prepare("SELECT id, user_id, amount, details FROM transactions WHERE details LIKE ? LIMIT 1");
    $tstmt->execute(["%\"request_id\":\"$request_id\"%"]);
    $t = $tstmt->fetch();
    if (!$t) {
      // nothing to refund
      http_response_code(200);
      echo json_encode(['status'=>'ok','message'=>'no matching transaction']);
      exit;
    }

    // Check if already refunded (store refunded flag in details)
    $details = json_decode($t['details'], true);
    if (!is_array($details)) $details = [];
    if (!empty($details['refunded']) && $details['refunded'] === true) {
      http_response_code(200);
      echo json_encode(['status'=>'ok','message'=>'already refunded']);
      exit;
    }

    // Refund: credit wallet + mark transaction refunded + insert a refund transaction
    $userId = intval($t['user_id'] ?? 0);
    $txAmount = floatval($t['amount'] ?? ($amount ?? 0));
    if ($userId > 0 && $txAmount > 0) {
      // Use transaction-safe update
      $pdo->beginTransaction();
      // Credit user wallet
      $creditStmt = $pdo->prepare("UPDATE users SET wallet = wallet + ? WHERE id = ?");
      $creditStmt->execute([$txAmount, $userId]);

      // Mark original transaction refunded (store refund metadata)
      $upd = $pdo->prepare("UPDATE transactions SET details = JSON_SET(COALESCE(details, '{}'), '$.refunded', true, '$.refund_payload', ?) WHERE id = ?");
      $upd->execute([json_encode($payload), $t['id']]);

      // Insert refund transaction
      $ins = $pdo->prepare("INSERT INTO transactions (user_id, type, amount, details, created_at) VALUES (?, 'refund', ?, ?, NOW())");
      $ins->execute([$userId, $txAmount, json_encode(['request_id'=>$request_id,'webhook'=>$payload])]);

      $pdo->commit();

      // Optionally send FCM / notify user
      if (function_exists('sendFcmNotification')) sendFcmNotification($userId, 'Transaction refunded', "₦" . number_format($txAmount,2) . " was refunded to your wallet");

      http_response_code(200);
      echo json_encode(['status'=>'ok','message'=>'refunded','amount'=>$txAmount]);
      exit;
    } else {
      http_response_code(200);
      echo json_encode(['status'=>'ignored','message'=>'user missing or zero amount']);
      exit;
    }
  }

  // Unhandled statuses: log and return 200
  http_response_code(200);
  echo json_encode(['status'=>'ok','message'=>'status not handled','incoming_status'=>$status]);
  exit;

} catch (Exception $e) {
  if ($pdo->inTransaction()) $pdo->rollBack();
  http_response_code(500);
  echo json_encode(['status'=>'error','message'=>$e->getMessage()]);
  exit;
}
