<?php
require __DIR__ . '/../ebills_client.php';
header('Content-Type: application/json');

$input = json_decode(file_get_contents('php://input'), true);
if (empty($input['customer_id']) || empty($input['service_id'])) {
  http_response_code(400); echo json_encode(['code'=>'missing_fields']); exit;
}

$resp = ebills_request('POST', 'verify-customer', $input);
if ($resp['status_code'] >= 200 && $resp['status_code'] < 300) echo json_encode($resp['body']);
else { http_response_code(502); echo json_encode(['error'=>'verify failed','raw'=>$resp]); }
