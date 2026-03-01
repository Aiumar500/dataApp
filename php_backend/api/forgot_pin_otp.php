<?php
require_once 'init.php';

$phone = $_POST['phone'] ?? '';

$user = $db->fetch("SELECT id FROM users WHERE phone=?", [$phone]);
if (!$user) {
  echo json_encode(['status'=>false,'message'=>'User not found']);
  exit;
}

$otp = rand(100000, 999999);
$db->query("UPDATE users SET reset_otp=?, otp_expires=DATE_ADD(NOW(), INTERVAL 10 MINUTE) WHERE phone=?", [$otp, $phone]);

// TODO: Send OTP via SMS gateway
// sendSms($phone, "Your reset OTP is $otp");

echo json_encode(['status'=>true,'message'=>'OTP sent']);
