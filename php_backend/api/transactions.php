<?php
// backend/api/transactions.php
require_once __DIR__.'/db.php';
require_once __DIR__.'/jwt.php';
$user = require_auth();
$stmt = $pdo->prepare("SELECT * FROM transactions WHERE user_id = ? ORDER BY id DESC LIMIT 200");
$stmt->execute([$user['id']]);
echo json_encode(['status'=>'success','data'=>$stmt->fetchAll()]);
