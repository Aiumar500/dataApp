<?php
$payload = file_get_contents("php://input");
$signature = $_SERVER['HTTP_X_PAYSTACK_SIGNATURE'];

$expected = hash_hmac('sha512', $payload, PAYSTACK_SECRET);
if ($signature !== $expected) {
    http_response_code(403);
    exit;
}

$data = json_decode($payload, true);
if ($data['event'] !== 'charge.success') exit;
