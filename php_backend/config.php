<?php
// Replace placeholders with real credentials and keep this file secure (chmod 600)
return [
  'db' => [
    'host' => 'sql300.infinityfree.com',
    'dbname' => 'if0_40834253_bashdatasub',
    'user' => 'if0_40834253',
    'pass' => '30067510Ai',
    'charset' => 'utf8mb4',
  ],
  // eBills credentials
  'ebills' => [
    // Base documented API root: https://ebills.africa/wp-json
    'auth_url' => 'https://ebills.africa/wp-json/jwt-auth/v1/token',
    'api_base' => 'https://ebills.africa/wp-json/api/v2/',
    'username' => 'isyakuabubakarumar234@gmail.com',
    'password' => '30067510Ai#',
    'user_pin' => '1234', // used to verify webhook signatures
  ],
  // Paystack / other config placeholders (if used)
  'paystack' => [
    'secret' => 'sk_live_c2542e21dfa299f4913acc4111eebc8d3c029086',
  ],
  'logging' => [
    'dir' => __DIR__ . '/logs',
  ],
];
