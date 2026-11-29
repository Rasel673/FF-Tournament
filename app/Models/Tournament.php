<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Tournament extends Model
{
    protected $fillable = [
        'match_number',
        'category_id',
        'moderator_id',
        'title',
        'image_path',
        'banner_image_path',
        'tutorial_image_path',
        'map',
        'type',
        'entry_fee',
        'prize',
        'moderator_commission',
        'is_commission_paid',
        'prize_pool_distribution',
        'per_kill',
        'slots',
        'start_time',
        'open_time',
        'status',
        'room_id',
        'room_password',
        'proof_image',
        'result_note',
        'admin_review_note',
        'tutorial_video_url',
        'rules_title',
        'rules',
    ];

    protected function casts(): array
    {
        return [
            'start_time' => 'datetime',
            'open_time' => 'datetime',
            'prize_pool_distribution' => 'array',
            'moderator_commission' => 'integer',
            'is_commission_paid' => 'boolean',
        ];
    }

    protected static function booted(): void
    {
        static::creating(function (Tournament $tournament) {
            if (empty($tournament->match_number)) {
                $nextId = (static::max('id') ?? 0) + 1;
                $tournament->match_number = 'No.' . (206500 + $nextId);
            }
        });
    }

    public function category(): BelongsTo
    {
        return $this->belongsTo(Category::class);
    }

    public function moderator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'moderator_id');
    }

    public function registrations(): HasMany
    {
        return $this->hasMany(Registration::class);
    }

    public function results(): HasMany
    {
        return $this->hasMany(Result::class)->orderByRaw('position is null, position asc');
    }

    /** Adds registrations_count and is_joined (for the given user) to the query. */
    public function scopeWithUserState(Builder $query, int $userId): Builder
    {
        return $query->withCount('registrations')
            ->withExists(['registrations as is_joined' => fn ($q) => $q->where('user_id', $userId)]);
    }

    protected function resolveUploadUrl(?string $path): ?string
    {
        if (! $path) {
            return null;
        }

        if (filter_var($path, FILTER_VALIDATE_URL)) {
            return $path;
        }

        return asset('uploads/' . ltrim($path, '/'));
    }

    public function getImageUrlAttribute(): ?string
    {
        return $this->resolveUploadUrl($this->image_path) ?? $this->category?->image_url;
    }

    public function getBannerImageUrlAttribute(): ?string
    {
        return $this->resolveUploadUrl($this->banner_image_path)
            ?? $this->resolveUploadUrl($this->image_path)
            ?? $this->category?->image_url;
    }

    public function getTutorialImageUrlAttribute(): ?string
    {
        return $this->resolveUploadUrl($this->tutorial_image_path)
            ?? $this->banner_image_url;
    }

    public function getProofImageUrlAttribute(): ?string
    {
        return $this->resolveUploadUrl($this->proof_image);
    }

    public function getFormattedStartsInAttribute(): array
    {
        $diff = 0;
        if ($this->start_time) {
            $diff = max(0, now()->diffInSeconds($this->start_time, false));
        }

        $hours = floor($diff / 3600);
        $minutes = floor(($diff % 3600) / 60);
        $seconds = $diff % 60;

        return [
            'total_seconds' => (int) $diff,
            'hours' => (int) $hours,
            'minutes' => (int) $minutes,
            'seconds' => (int) $seconds,
            'formatted' => sprintf('%dh : %02dm : %02ds', $hours, $minutes, $seconds),
        ];
    }

    /**
     * Split multi-line rules text into clean non-empty lines.
     */
    public static function parseRulesLines(string|array|null $raw): array
    {
        if (empty($raw)) {
            return [];
        }

        $items = is_array($raw)
            ? $raw
            : preg_split('/\r\n|\r|\n/', (string) $raw);

        return array_values(array_filter(array_map(
            static fn ($line) => trim((string) $line),
            $items ?: []
        ), static fn ($line) => $line !== ''));
    }

    public function getEffectiveRulesTitleAttribute(): string
    {
        $ownTitle = trim((string) ($this->rules_title ?? ''));
        if ($ownTitle !== '') {
            return $ownTitle;
        }

        $globalTitle = trim((string) (Setting::get('default_rules_title', '') ?? ''));
        return $globalTitle !== '' ? $globalTitle : 'Match Rules';
    }

    public function getEffectiveTutorialVideoUrlAttribute(): ?string
    {
        $ownUrl = trim((string) ($this->tutorial_video_url ?? ''));
        if ($ownUrl !== '') {
            return $ownUrl;
        }

        $globalUrl = trim((string) (Setting::get('default_tutorial_video_url', '') ?? ''));
        return $globalUrl !== '' ? $globalUrl : null;
    }

    public function getRulesListAttribute(): array
    {
        $ownLines = self::parseRulesLines($this->rules);
        if (! empty($ownLines)) {
            return $ownLines;
        }

        return self::parseRulesLines(Setting::get('default_match_rules'));
    }

    public function getPrizePoolListAttribute(): array
    {
        if (! empty($this->prize_pool_distribution) && is_array($this->prize_pool_distribution)) {
            return $this->prize_pool_distribution;
        }

        if ($this->prize > 0) {
            $first = (int) round($this->prize * 0.41);
            $second = (int) round($this->prize * 0.28);
            $third = (int) round($this->prize * 0.20);
            $fourth = max(0, $this->prize - $first - $second - $third);

            return [
                ['position' => 'Winner', 'prize' => $first, 'prize_formatted' => $first . ' Taka'],
                ['position' => '2nd Position', 'prize' => $second, 'prize_formatted' => $second . ' Taka'],
                ['position' => '3rd Position', 'prize' => $third, 'prize_formatted' => $third . ' Taka'],
                ['position' => '4th Position', 'prize' => $fourth, 'prize_formatted' => $fourth . ' Taka'],
            ];
        }

        return [];
    }

    public function getTotalEntryPoolAttribute(): int
    {
        return (int) ($this->slots * $this->entry_fee);
    }

    public function getActualEntryPoolAttribute(): int
    {
        $count = $this->registrations_count ?? $this->registrations()->count();
        return (int) ($count * $this->entry_fee);
    }

    public function getRewardPool70Attribute(): int
    {
        return (int) round($this->total_entry_pool * 0.70);
    }

    public function getModeratorShare10Attribute(): int
    {
        return (int) round($this->total_entry_pool * 0.10);
    }

    public function getAdminShare20Attribute(): int
    {
        return (int) round($this->total_entry_pool * 0.20);
    }
}
