<?php

namespace App\Jobs;

use App\Events\CampaignUpdated;
use App\Models\LoyaltyCard;
use App\Models\NotificationCampaign;
use App\Services\Campaigns\CampaignRecipientResolver;
use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Queue\SerializesModels;

/**
 * Résout les destinataires d'une campagne mise en file (`status = queued`)
 * et dispatche les jobs d'envoi individuels hors de la requête HTTP.
 */
class DispatchCampaignNotifications implements ShouldQueue
{
    use Dispatchable, InteractsWithQueue, Queueable, SerializesModels;

    public int $tries = 3;

    public int $backoff = 5;

    public function __construct(public int $campaignId) {}

    public function handle(CampaignRecipientResolver $resolver): void
    {
        $campaign = NotificationCampaign::with('restaurant')->find($this->campaignId);
        if (! $campaign || ! $campaign->restaurant) {
            return;
        }

        $restaurant = $campaign->restaurant;
        if ($restaurant->isFcmSuspended()) {
            $campaign->update(['status' => 'failed']);
            event(new CampaignUpdated($campaign));

            return;
        }

        $target = $campaign->target ?? [];
        $clientIds = $target['recipient_client_ids'] ?? [];

        if (empty($clientIds)) {
            $recipientType = (string) ($target['recipient_type'] ?? 'all');
            $resolved = $resolver->resolve($restaurant, $recipientType);

            if ($campaign->type === 'reward' && $resolved->isNotEmpty()) {
                $resolved = LoyaltyCard::where('restaurant_id', $restaurant->id)
                    ->whereIn('client_id', $resolved)
                    ->where('status', 'reward_available')
                    ->pluck('client_id')
                    ->unique()
                    ->values();
            }

            $clientIds = $resolved->all();
            $target['recipient_client_ids'] = $clientIds;
            $target['recipients_count'] = count($clientIds);
        }

        $campaign->update([
            'target' => $target,
            'status' => 'sent',
            'sent_at' => $campaign->sent_at ?? now(),
        ]);

        foreach ($clientIds as $clientId) {
            SendCampaignNotification::dispatch($campaign->id, (int) $clientId);
        }

        event(new CampaignUpdated($campaign));
    }
}
