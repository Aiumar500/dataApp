<?php
function jsonResponse($data, $code = 200) {
  http_response_code($code);
  header('Content-Type: application/json');
  echo json_encode($data);
  exit;
}

function saveTransactionSimple(PDO $pdo, $userId, $type, $amount, $details = null) {
  $stmt = $pdo->prepare("INSERT INTO transactions (user_id, type, amount, details) VALUES (?, ?, ?, ?)");
  return $stmt->execute([$userId, $type, $amount, $details]);
}
