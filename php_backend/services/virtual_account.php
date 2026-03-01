<?php

function createVirtualAccount($user) {
    $payload = [
        "customer" => [
            "email" => $user['email'] ?? $user['phone']."@bashdatasub.com",
            "first_name" => $user['name']
        ],
        "preferred_bank" => "wema-bank"
    ];

    $ch = curl_init("https://api.paystack.co/dedicated_account");
    curl_setopt_array($ch, [
        CURLOPT_HTTPHEADER => [
            "Authorization: Bearer ".PAYSTACK_SECRET,
            "Content-Type: application/json"
        ],
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST => true,
        CURLOPT_POSTFIELDS => json_encode($payload)
    ]);

    $res = json_decode(curl_exec($ch), true);
    curl_close($ch);

    if (!$res['status']) {
        throw new Exception("Virtual account creation failed");
    }

    return [
        "bank_name" => $res['data']['bank']['name'],
        "account_number" => $res['data']['account_number'],
        "account_name" => $res['data']['account_name'],
        "provider" => "paystack"
    ];
}
