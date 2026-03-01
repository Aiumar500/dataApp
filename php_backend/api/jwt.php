<?php
// backend/api/jwt.php
function jwt_encode($payload) {
  $cfg = require __DIR__.'/config.php';
  $key = $cfg['jwt_key'];
  $header = base64_encode(json_encode(['alg'=>'HS256','typ'=>'JWT']));
  $payload = base64_encode(json_encode($payload));
  $sig = base64_encode(hash_hmac('sha256', "$header.$payload", $key, true));
  return "$header.$payload.$sig";
}

function jwt_decode($token) {
  $cfg = require __DIR__.'/config.php';
  $key = $cfg['jwt_key'];
  $parts = explode('.', $token);
  if (count($parts) !== 3) return false;
  list($h,$p,$s) = $parts;
  $expected = base64_encode(hash_hmac('sha256', "$h.$p", $key, true));
  if (!hash_equals($expected, $s)) return false;
  return json_decode(base64_decode($p), true);
}

function require_auth() {
  $headers = getallheaders();
  $auth = $headers['Authorization'] ?? $headers['authorization'] ?? '';
  if (!$auth) { echo json_encode(['status'=>'error','message'=>'No token']); exit; }
  $token = preg_replace('/^Bearer\s+/','',$auth);
  $data = jwt_decode($token);
  if (!$data) { echo json_encode(['status'=>'error','message'=>'Invalid token']); exit; }
  return $data; // typically contains ['id' => user_id, 'iat' => ...]
}
