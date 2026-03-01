<?php
// backend/api/wallet_util.php
require_once __DIR__.'/db.php';

function wallet_balance($user_id) {
  global $pdo;
  $q = $pdo->prepare("SELECT balance FROM wallet WHERE user_id = ? LIMIT 1");
  $q->execute([$user_id]);
  $r = $q->fetch();
  return $r ? floatval($r['balance']) : 0.0;
}

function deduct_wallet($user_id, $amount) {
  global $pdo;
  $bal = wallet_balance($user_id);
  if ($bal < $amount) return ['status'=>false,'message'=>'Insufficient balance'];
  $u = $pdo->prepare("UPDATE wallet SET balance = balance - ? WHERE user_id = ?");
  $u->execute([$amount, $user_id]);
  return ['status'=>true];
}

function credit_wallet($user_id, $amount) {
  global $pdo;
  $u = $pdo->prepare("INSERT INTO wallet(user_id, balance) VALUES(?,?) ON DUPLICATE KEY UPDATE balance = balance + VALUES(balance)");
  $u->execute([$user_id, $amount]);
  return true;
}
