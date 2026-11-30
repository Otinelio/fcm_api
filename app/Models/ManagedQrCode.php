<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ManagedQrCode extends Model
{
    use HasFactory;

    protected $table = 'managed_qr_codes';

    protected $fillable = [
        'code',
        'batch_id',
        'status',
        'target_url',
        'restaurant_id',
        'merchant_name',
        'location_label',
        'notes',
        'configured_by_name',
        'configured_at',
        'scan_count',
        'last_scanned_at',
    ];

    protected function casts(): array
    {
        return [
            'configured_at' => 'datetime',
            'last_scanned_at' => 'datetime',
            'scan_count' => 'integer',
        ];
    }

    public function restaurant(): BelongsTo
    {
        return $this->belongsTo(Restaurant::class, 'restaurant_id');
    }

    public function isConfigured(): bool
    {
        return $this->status === 'assigned' && !empty($this->target_url);
    }

    public function recordScan(): void
    {
        $this->increment('scan_count');
        $this->updateQuietly([
            'last_scanned_at' => now(),
        ]);
    }

    public function buildRedirectUrl(): string
    {
        return config('app.url') . '/q/' . $this->code;
    }
}
