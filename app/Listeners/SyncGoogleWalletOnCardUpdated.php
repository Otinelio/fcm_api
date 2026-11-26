<?php

namespace App\Listeners;

use App\Events\LoyaltyCardUpdated;
use App\Services\Wallet\GoogleWalletService;
use Illuminate\Contracts\Queue\ShouldQueue;

class SyncGoogleWalletOnCardUpdated implements ShouldQueue
{
    public function __construct(
        private readonly GoogleWalletService $googleWallet,
    ) {}

    public function handle(LoyaltyCardUpdated $event): void
    {
        $this->googleWallet->syncCardObject($event->card);
    }
}

