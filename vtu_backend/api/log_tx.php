<?php
require_once "db.php";

function log_tx($user_id, $type, $amount, $status, $details = "")
{
    global $db;
    $q = $db->prepare("INSERT INTO transactions(user_id, type, amount, status, details)
                       VALUES(?,?,?,?,?)");
    $q->execute([$user_id, $type, $amount, $status, $details]);
}
