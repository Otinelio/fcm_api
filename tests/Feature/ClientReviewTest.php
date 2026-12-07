<?php

namespace Tests\Feature;

use App\Models\Client;
use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\Restaurant;
use App\Models\Review;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class ClientReviewTest extends TestCase
{
    use RefreshDatabase;

    public function test_client_can_create_fetch_and_update_review_without_duplicates(): void
    {
        $restaurant = Restaurant::create([
            'name' => 'Chez Awa',
            'category' => 'Restauration',
            'email' => 'awa@test.tg',
            'password' => bcrypt('secret'),
        ]);

        $program = LoyaltyProgram::create([
            'restaurant_id' => $restaurant->id,
            'type' => 'stamps',
            'name' => 'Tampons',
            'is_active' => true,
            'config' => ['goal' => 10],
        ]);

        $client = Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => 'Koffi',
            'phone' => '+22890001234',
            'email' => 'koffi@test.tg',
            'password' => bcrypt('secret'),
        ]);

        $card = LoyaltyCard::create([
            'client_id' => $client->id,
            'restaurant_id' => $restaurant->id,
            'loyalty_program_id' => $program->id,
            'status' => 'active',
            'progress' => ['stamps_current' => 1],
        ]);

        $token = $client->createToken('client-app')->plainTextToken;

        // 1. Aucun avis au départ
        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson("/api/reviews/mine?card_id={$card->id}")
            ->assertOk()
            ->assertJsonPath('review', null);

        // 2. Création initiale
        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/reviews', [
                'card_id' => $card->id,
                'rating' => 4,
                'comment' => 'Très bon accueil',
            ])
            ->assertOk()
            ->assertJsonPath('updated', false)
            ->assertJsonPath('review.rating', 4);

        // 3. Récupération de l'avis sauvegardé
        $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson("/api/reviews/mine?card_id={$card->id}")
            ->assertOk()
            ->assertJsonPath('review.rating', 4)
            ->assertJsonPath('review.comment', 'Très bon accueil');

        // 4. Modification sans doublon
        $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/reviews', [
                'card_id' => $card->id,
                'rating' => 5,
                'comment' => 'Finalement parfait !',
            ])
            ->assertOk()
            ->assertJsonPath('updated', true)
            ->assertJsonPath('review.rating', 5)
            ->assertJsonPath('review.comment', 'Finalement parfait !');

        $this->assertSame(1, Review::where('client_id', $client->id)->where('restaurant_id', $restaurant->id)->count());
    }
}
