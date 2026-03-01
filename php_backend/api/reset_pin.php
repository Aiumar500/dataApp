<?php
require_once 'init.php';

$phone = $_POST['phone'] ?? '';
$otp = $_POST['otp'] ?? '';
$newPin = $_POST['new_pin'] ?? '';

$user = $db->fetch(
  "SELECT id FROM users WHERE phone=? AND reset_otp=? AND otp_expires > NOW()",
  [$phone, $otp]
);

if (!$user) {
  echo json_encode(['status'=>false,'message'=>'Invalid or expired OTP']);
  exit;
}

$hash = password_hash($newPin, PASSWORD_BCRYPT);
$db->query(
  "UPDATE users SET pin=?, reset_otp=NULL, otp_expires=NULL WHERE phone=?",
  [$hash, $phone]
);

echo json_encode(['status'=>true,'message'=>'PIN reset successful']);
