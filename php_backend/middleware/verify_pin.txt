function verifyTransactionPin($userId, $pin) {
    $stmt = db()->prepare("SELECT transaction_pin FROM users WHERE id=?");
    $stmt->execute([$userId]);
    $hash = $stmt->fetchColumn();

    if (!$hash || !password_verify($pin, $hash)) {
        jsonError("Invalid transaction PIN");
    }
}
