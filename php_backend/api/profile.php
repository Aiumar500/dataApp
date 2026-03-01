<?php
require_once 'config/database.php';
require_once 'helpers/response.php';
require_once 'helpers/auth.php';

$user = authenticate();

$stmt = $pdo->prepare("
  SELECT u.name, u.phone, u.email,
         u.virtual_account_number, u.virtual_account_bank,
         w.balance
  FROM users u
  JOIN wallets w ON u.id = w.user_id
  WHERE u.id = ?
");
$stmt->execute([$user->id]);
$data = $stmt->fetch(PDO::FETCH_ASSOC);

jsonResponse(true, 'Profile loaded', $data);
