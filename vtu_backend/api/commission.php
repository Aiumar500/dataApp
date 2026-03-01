<?php

function apply_commission($service, $amount)
{
    // You can adjust these commissions anytime
    $rates = [
        "airtime" => 0.02,        // 2%
        "data" => 0.05,           // 5%
        "cable" => 0.03,          // 3%
        "electricity" => 0.01,    // 1%
        "exam_pin" => 0.05,       // 5%
    ];

    $rate = isset($rates[$service]) ? $rates[$service] : 0;

    $discount = $amount * $rate;
    $userPays = $amount - $discount;
    $profit = $discount;

    return [
        "user_amount" => round($userPays, 2),
        "profit" => round($profit, 2),
    ];
}
