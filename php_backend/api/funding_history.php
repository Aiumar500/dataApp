<?php
require_once '../config/db.php';
require_once '../middleware/auth.php';

$user = authUser();

$stmt = $pdo->prepare("
  SELECT reference, amount, status, created_at
  FROM funding_history
  WHERE user_id = ?
  ORDER BY id DESC
");
$stmt->execute([$user['id']]);

echo json_encode([
  'status' => true,
  'data' => $stmt->fetchAll(PDO::FETCH_ASSOC)
]);
