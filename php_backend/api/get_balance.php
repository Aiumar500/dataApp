<?php
require __DIR__ . '/../ebills_client.php';
header('Content-Type: application/json');
try {
  $resp = ebills_request('GET', 'balance', null);
  if ($resp['status_code'] === 200) {
    echo json_encode($resp['body']);
  } else {
    http_response_code(502);
    echo json_encode(['code'=>'wallet_error','message'=>'Unable to retrieve wallet balance','http_code'=>$resp['status_code'],'raw'=>$resp['body']]);
  }
} catch (Exception $e) {
  http_response_code(500);
  echo json_encode(['error'=>$e->getMessage()]);
}
