<?php
// backend/api/commission.php
function get_commission_rate($service) {
  // default rates -> you can change or load from DB
  $rates = [
    'airtime' => 0.02,
    'data' => 0.05,
    'cable' => 0.03,
    'electricity' => 0.01,
    'exam_pin' => 0.05
  ];
  return $rates[$service] ?? 0.0;
}

function apply_commission($service, $amount) {
  $rate = get_commission_rate($service);
  $profit = round($amount * $rate, 2);
  $userPays = round($amount - $profit, 2);
  return ['user_amount'=>$userPays, 'profit'=>$profit, 'rate'=>$rate];
}
