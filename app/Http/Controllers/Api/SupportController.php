<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Setting;
use App\Models\Tournament;

class SupportController extends Controller
{
    /** Profile > Support. Contact details and fairplay rules are managed from the admin panel (Settings). */
    public function index()
    {
        return response()->json([
            'data' => [
                'title' => 'Need any Help?',
                'subtitle' => 'Customer Support',
                'button_text' => 'Contact',
                'phone' => Setting::get('support_phone'),
                'whatsapp' => Setting::get('support_whatsapp'),
                'telegram' => Setting::get('support_telegram'),
                'email' => Setting::get('support_email'),
                'rules_title' => Setting::get('default_rules_title', 'Fairplay Rules'),
                'default_rules' => Tournament::parseRulesLines(Setting::get('default_match_rules')),
                'min_tournaments_for_moderator' => (int) Setting::get('min_tournaments_for_moderator', 5),
            ],
        ]);
    }
}
