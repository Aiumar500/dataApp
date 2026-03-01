<?php
// backend/api/log_tx.php
require_once __DIR__.'/db.php';
function log_tx($user_id, $service_type, $amount, $status, $details='') {
  global $pdo;
  $ins = $pdo->prepare("INSERT INTO transactions (user_id, service_type, amount, status, details) VALUES (?, ?, ?, ?, ?)");
  $ins->execute([$user_id, $service_type, $amount, $status, $details]);
}
