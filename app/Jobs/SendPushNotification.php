<?php

namespace App\Jobs;

use App\Services\Fcm\FcmService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class SendPushNotification implements ShouldQueue
{
    use Queueable;

    /**
     * Nombre de tentatives avant abandon définitif. FCM peut retourner
     * des 500/503 passagers — 3 essais suffisent sans saturer la queue.
     */
    public int $tries = 3;

    /**
     * Délai entre chaque tentative (en secondes). Backoff progressif :
     * 5s → 15s → 45s.
     *
     * @var int[]
     */
    public array $backoff = [5, 15, 45];

    /**
     * Nombre max d'exceptions non-gérées avant que le job soit
     * considéré comme définitivement échoué.
     */
    public int $maxExceptions = 2;

    public function __construct(
        public string $token,
        public array $notification,
        public array $data = [],
        public ?int $clientId = null,
        public ?string $type = null,
    ) {}

    /**
     * Execute the job.
     */
    public function handle(FcmService $fcm): void
    {
        $fcm->sendToToken(
            $this->token,
            $this->notification,
            $this->data,
            $this->clientId,
            $this->type ?? 'promo',
        );
    }
}
