<?php

namespace Database\Seeders;

use App\Models\Banner;
use App\Models\Category;
use App\Models\Notification;
use App\Models\Setting;
use App\Models\Tournament;
use Illuminate\Database\Seeder;

class ImageSeeder extends Seeder
{
    public function run(): void
    {
        // 1. Replace stray invoice/placeholder banners and populate gaming banners
        Banner::where('image_path', 'like', '%OsqIM1L4p8qfbrCP5eIBDyi4FNhPnS18Wio8BtMm%')->delete();

        $banners = [
            [
                'title' => 'কিভাবে টাকা ডিপোজিট করবেন?',
                'image_path' => 'banners/banner_deposit_bengali.jpg',
                'link_url' => null,
                'is_active' => true,
                'order' => 1,
            ],
            [
                'title' => 'Pro League Esports Championship',
                'image_path' => 'banners/banner_pro_league.jpg',
                'link_url' => null,
                'is_active' => true,
                'order' => 2,
            ],
            [
                'title' => 'Grand Prize Pool Rewards',
                'image_path' => 'banners/banner_prize_pool.jpg',
                'link_url' => null,
                'is_active' => true,
                'order' => 3,
            ],
            [
                'title' => 'Instant Deposit via bKash / Nagad',
                'image_path' => 'banners/banner_deposit_promo.jpg',
                'link_url' => null,
                'is_active' => true,
                'order' => 4,
            ],
        ];

        foreach ($banners as $b) {
            Banner::updateOrCreate(
                ['image_path' => $b['image_path']],
                $b
            );
        }

        // 2. Populate Category Images for all 8 modes
        $categoryImages = [
            'PRO LEAGUE'  => 'categories/cat_pro_league.jpg',
            'SURVIVAL'    => 'categories/cat_survival.jpg',
            'CS 4 VS 4'   => 'categories/cat_cs_4v4.jpg',
            'CLASH SQUAD' => 'categories/cat_clash_squad.jpg',
            'LONE WOLF'   => 'categories/cat_lone_wolf.jpg',
            'CS HEADSHOT' => 'categories/cat_cs_headshot.jpg',
            'LOSE 2 WIN'  => 'categories/cat_lose_2_win.jpg',
            'FREE MATCH'  => 'categories/cat_free_match.jpg',
        ];

        foreach ($categoryImages as $title => $path) {
            Category::where('title', $title)->update(['image_path' => $path]);
        }

        // 3. Populate Settings images & ensure support defaults are populated for dynamic API loading
        Setting::put('featured_game_icon', 'tournaments/match_icon_emblem.jpg');
        Setting::put('featured_game_banner', 'tournaments/featured_battle_art.jpg');
        Setting::put('default_tutorial_image', 'tournaments/tutorial_video_thumb.jpg');

        $supportDefaults = [
            'support_phone' => '+8801833025822',
            'support_whatsapp' => '+8801833025822',
            'support_telegram' => 'https://t.me/ff_tournament_support',
            'support_email' => 'support@fftournament.com',
        ];
        foreach ($supportDefaults as $k => $v) {
            if (empty(Setting::get($k))) {
                Setting::put($k, $v);
            }
        }

        // Seed initial global match rules only if never configured yet in Settings
        if (! Setting::where('key', 'default_rules_title')->exists()) {
            Setting::put('default_rules_title', 'SQUAD SCRIM MATCH RULES');
        }
        if (! Setting::where('key', 'default_match_rules')->exists()) {
            Setting::put('default_match_rules', implode("\n", [
                'ম্যাচে জয়েন করার সময় আপনার গেম আইডি ভালোভাবে মিলিয়ে নিন। গেম আইডির পরিবর্তে অন্য কিছু লিখলে ম্যাচ খেলতে দেওয়া হবে না।',
                'স্কোয়াডের সব সদস্যের গেম আইডির লেভেল কমপক্ষে ৪০ হতে হবে। লেভেল ৪০-এর নিচে হলে ম্যাচ খেলতে দেওয়া হবে না।',
                'Custom Room-এ জয়েন করার সময় স্কোয়াডের সবাইকে একসঙ্গে গ্রুপে নিয়ে জয়েন করতে হবে। আলাদা করে জয়েন করার কারণে অন্য দলের প্লেয়ার আপনার দলে ঢুকে গেলে কর্তৃপক্ষ দায়ী থাকবে না।',
            ]));
        }

        // 4. Populate Tournament images & refresh future start times on open demo matches so live countdowns work
        $tournaments = Tournament::orderBy('id')->get();
        $thumbCycle = [
            'tournaments/match_icon_emblem.jpg',
            'tournaments/match_portrait_hero.jpg',
            'tournaments/match_thumb_solo1.jpg',
            'tournaments/match_thumb_solo2.jpg',
        ];

        foreach ($tournaments as $index => $t) {
            $img = $t->status === 'completed'
                ? ($t->id % 2 === 0 ? 'tournaments/match_thumb_solo1.jpg' : 'tournaments/match_thumb_solo2.jpg')
                : ($t->type === 'Squad' ? 'tournaments/match_portrait_hero.jpg' : $thumbCycle[$index % count($thumbCycle)]);

            $updates = [
                'image_path' => $img,
                'banner_image_path' => 'tournaments/match_portrait_hero.jpg',
                'tutorial_image_path' => 'tournaments/tutorial_video_thumb.jpg',
            ];

            if (in_array($t->status, ['active', 'upcoming'], true) && $t->start_time && $t->start_time->isPast()) {
                $hoursAhead = 6 + ($index * 3);
                $updates['start_time'] = now()->addHours($hoursAhead)->addMinutes(24);
            }

            $t->update($updates);
        }

        // 5. Update placeholder URLs in Notifications table to use local uploaded images
        Notification::where('title', 'Welcome to FF Tournament')->update([
            'large_image' => 'banners/banner_pro_league.jpg',
            'small_icon'  => 'notifications/notif_icon_ff.jpg',
        ]);
        Notification::where('title', 'New tournaments are available')->update([
            'large_image' => 'notifications/notif_banner_prize.jpg',
            'small_icon'  => 'notifications/notif_icon_ff.jpg',
        ]);
        Notification::where('title', 'Play fair and have fun')->update([
            'small_icon'  => 'notifications/notif_icon_ff.jpg',
        ]);
    }
}
