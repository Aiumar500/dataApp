<?php
require '../bootstrap.php';
$user = authUser();

$pin = $_POST['pin'] ?? null;
if (!$pin || strlen($pin) != 4) {
    jsonError("Invalid PIN");
}

$hash = password_hash($pin, PASSWORD_BCRYPT);

db()->prepare("
  UPDATE users 
  SET transaction_pin = ?, pin_created_at = NOW()
  WHERE id = ?
")->execute([$hash, $user['id']]);

jsonSuccess("Transaction PIN set successfully");
