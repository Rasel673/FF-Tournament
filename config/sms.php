<?php

return [
    'driver' => env('SMS_DRIVER'),   // log | bulksmsbd | globalitbd
    'url' => env('SMS_API_URL'),
    'client_id' => env('SMS_CLIENT_ID'),
    'client_secret' => env('SMS_CLIENT_SECRET'),
    'sender_id' => env('SMS_SENDER_ID'),
    'api_key' => env('SMS_API_KEY'),
];

