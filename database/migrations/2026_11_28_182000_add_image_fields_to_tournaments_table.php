<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('tournaments', function (Blueprint $table) {
            $table->string('image_path')->nullable()->after('title');
            $table->string('banner_image_path')->nullable()->after('image_path');
            $table->string('tutorial_image_path')->nullable()->after('banner_image_path');
        });
    }

    public function down(): void
    {
        Schema::table('tournaments', function (Blueprint $table) {
            $table->dropColumn(['image_path', 'banner_image_path', 'tutorial_image_path']);
        });
    }
};
