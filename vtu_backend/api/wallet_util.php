<?php
require_once "db.php";

function deduct_wallet($user_id, $amount)
{
    global $db;

    // Check wallet balance
    $q = $db->prepare("SELECT balance FROM wallet WHERE user_id=? LIMIT 1");
    $q->execute([$user_id]);
    $wallet = $q->fetch(PDO::FETCH_ASSOC);

    if (!$wallet || $wallet["balance"] < $amount) {
        return ["status" => false, "message" => "Insufficient wallet balance"];
    }

    // Deduct
    $update = $db->prepare("UPDATE wallet SET balance = balance - ? WHERE user_id=?");
    $update->execute([$amount, $user_id]);

    return ["status" => true];
}
