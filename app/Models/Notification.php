<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Notification extends Model
{
    protected $fillable = [
        'user_id',
        'target',
        'external_id',
        'title',
        'description',
        'large_image',
        'small_icon',
        'small_image',
        'data',
        'onesignal_id',
        'recipients_count',
        'status',
        'error_message',
    ];

    protected $casts = [
        'data' => 'array',
        'recipients_count' => 'integer',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    protected function resolveImageUrl(?string $path): ?string
    {
        if (! $path) {
            return null;
        }

        if (filter_var($path, FILTER_VALIDATE_URL)) {
            return $path;
        }

        $clean = ltrim($path, '/');
        if (file_exists(public_path('uploads/' . $clean))) {
            return asset('uploads/' . $clean);
        }

        if (file_exists(public_path('storage/' . $clean))) {
            return asset('storage/' . $clean);
        }

        return null;
    }

    public function getLargeImageUrlAttribute(): ?string
    {
        return $this->resolveImageUrl($this->large_image);
    }

    public function setSmallImageAttribute($value): void
    {
        $this->attributes['small_icon'] = $value;
    }

    public function getSmallIconUrlAttribute(): ?string
    {
        $icon = $this->small_icon ?? $this->attributes['small_icon'] ?? null;

        return $this->resolveImageUrl($icon);
    }

    public function getSmallImageUrlAttribute(): ?string
    {
        return $this->getSmallIconUrlAttribute();
    }
}
