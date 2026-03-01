<?php
// ebills_client.php - thin client for eBills API (auth + calls)
$config = require __DIR__ . '/config.php';

function log_debug($name, $content) {
  $cfg = require __DIR__ . '/config.php';
  $dir = $cfg['logging']['dir'] ?? (__DIR__ . '/logs');
  if (!is_dir($dir)) @mkdir($dir, 0750, true);
  file_put_contents($dir . "/$name.log", date('c') . " " . print_r($content, true) . PHP_EOL, FILE_APPEND);
}

/** Obtain JWT token and cache it for reuse.
 *  Token lifetime documented ~7 days; we store token + expiry in a local file.
 */
function get_ebills_token() {
  $cfg = require __DIR__ . '/config.php';
  $cacheFile = __DIR__ . '/.ebills_token_cache.json';
  if (file_exists($cacheFile)) {
    $cached = json_decode(file_get_contents($cacheFile), true);
    if (!empty($cached['token']) && !empty($cached['expires_at']) && time() < intval($cached['expires_at'])) {
      return $cached['token'];
    }
  }

  $payload = json_encode(['username' => $cfg['ebills']['username'], 'password' => $cfg['ebills']['password']]);
  $ch = curl_init($cfg['ebills']['auth_url']);
  curl_setopt($ch, CURLOPT_POST, true);
  curl_setopt($ch, CURLOPT_POSTFIELDS, $payload);
  curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
  curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
  $resp = curl_exec($ch);
  $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
  curl_close($ch);

  log_debug('ebills_auth', ['http_code' => $code, 'response' => $resp]);

  if ($resp === false) throw new Exception("Failed to contact eBills auth endpoint");

  $data = json_decode($resp, true);
  if (!isset($data['token'])) {
    throw new Exception("eBills auth failed: " . ($data['message'] ?? $resp));
  }

  // token valid; cache for 6 days (token expires after 7 days per doc)
  $expiresAt = time() + (6 * 24 * 3600);
  file_put_contents($cacheFile, json_encode(['token' => $data['token'], 'expires_at' => $expiresAt]));
  return $data['token'];
}

/** Generic GET/POST request to eBills API */
function ebills_request($method, $path, $body = null) {
  $cfg = require __DIR__ . '/config.php';
  $token = get_ebills_token();
  $url = rtrim($cfg['ebills']['api_base'], '/') . '/' . ltrim($path, '/');
  $ch = curl_init($url);
  curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
  $headers = ["Authorization: Bearer $token", "Content-Type: application/json"];
  curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
  if (strtoupper($method) === 'POST') {
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($body));
  }
  $resp = curl_exec($ch);
  $code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
  curl_close($ch);
  log_debug('ebills_req', ['url'=>$url,'method'=>$method,'body'=>$body,'http_code'=>$code,'resp'=>$resp]);
  return ['status_code' => $code, 'body' => $resp ? json_decode($resp, true) : null];
}
