<?php
require __DIR__ . '/../ebills_client.php';
header('Content-Type: application/json');

$service_id = $_GET['service_id'] ?? null;
$path = 'variations/data';
if ($service_id) $path .= "?service_id=" . urlencode($service_id);

try {
  $resp = ebills_request('GET', $path, null);
  if ($resp['status_code'] === 200) echo json_encode($resp['body']);
  else { http_response_code(502); echo json_encode(['error'=>'ebills error','code'=>$resp['status_code'],'raw'=>$resp['body']]); }
} catch (Exception $e) {
  http_response_code(500); echo json_encode(['error'=>$e->getMessage()]);
}
