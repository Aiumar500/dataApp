<?php
require_once '../config/db.php';
require_once '../middleware/auth.php';

$user = authUser(); // from JWT
$data = json_decode(file_get_contents("php://input"), true);

$oldPin = $data['old_pin'] ?? '';
$newPin = $data['new_pin'] ?? '';

if (!$oldPin || !$newPin) {
    echo json_encode(['status'=>false,'message'=>'Invalid request']);
    exit;
}

$stmt = $db->prepare("SELECT pin FROM users WHERE id=?");
$stmt->execute([$user['id']]);
$row = $stmt->fetch();

if (!password_verify($oldPin, $row['pin'])) {
    echo json_encode(['status'=>false,'message'=>'Old PIN incorrect']);
    exit;
}

$newHash = password_hash($newPin, PASSWORD_BCRYPT);
$upd = $db->prepare("UPDATE users SET pin=? WHERE id=?");
$upd->execute([$newHash, $user['id']]);

echo json_encode(['status'=>true,'message'=>'PIN updated successfully']);-