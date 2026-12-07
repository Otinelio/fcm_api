<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\LoyaltyCard;
use App\Models\Restaurant;
use App\Models\Review;
use App\Services\NotificationDispatcher;
use Illuminate\Http\Request;

class ReviewController extends Controller
{
    public function __construct(
        private readonly NotificationDispatcher $notifications,
    ) {}

    /**
     * Merchant: Get all reviews for their restaurant
     */
    public function index(Request $request)
    {
        // $request->user() IS the Restaurant model (Sanctum guard for
        // merchant routes authenticates via the restaurants table).
        $restaurant = $request->user();

        $reviews = Review::with('client:id,first_name,last_name,phone')
            ->where('restaurant_id', $restaurant->id)
            ->latest()
            ->get();

        $averageRating = $reviews->avg('rating') ?? 0;
        $totalReviews = $reviews->count();

        return response()->json([
            'average_rating' => round($averageRating, 1),
            'total_reviews' => $totalReviews,
            'reviews' => $reviews,
        ]);
    }

    /**
     * Client: Fetch their existing review for a restaurant (via card_id)
     */
    public function mine(Request $request)
    {
        $validated = $request->validate([
            'card_id' => 'required|exists:loyalty_cards,id',
        ]);

        $client = $request->user();
        $card = LoyaltyCard::where('id', $validated['card_id'])
            ->where('client_id', $client->id)
            ->firstOrFail();

        $review = Review::where('client_id', $client->id)
            ->where('restaurant_id', $card->restaurant_id)
            ->latest('id')
            ->first();

        return response()->json([
            'review' => $review,
        ]);
    }

    /**
     * Client: Submit or update a review for a restaurant
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'card_id' => 'required|exists:loyalty_cards,id',
            'rating' => 'required|integer|min:1|max:5',
            'comment' => 'nullable|string|max:1000',
        ]);

        $client = $request->user();
        $card = LoyaltyCard::where('id', $validated['card_id'])
            ->where('client_id', $client->id)
            ->firstOrFail();

        $review = Review::where('client_id', $client->id)
            ->where('restaurant_id', $card->restaurant_id)
            ->latest('id')
            ->first();

        $isNew = $review === null;
        if ($isNew) {
            $review = Review::create([
                'client_id' => $client->id,
                'restaurant_id' => $card->restaurant_id,
                'rating' => $validated['rating'],
                'comment' => $validated['comment'] ?? null,
            ]);
        } else {
            $review->update([
                'rating' => $validated['rating'],
                'comment' => $validated['comment'] ?? null,
            ]);
        }

        if ($isNew) {
            $restaurant = Restaurant::find($card->restaurant_id);
            if ($restaurant) {
                $this->notifications->send(
                    $restaurant,
                    'merchant_new_review',
                    'Nouvel avis ⭐',
                    "{$client->first_name} vous a laissé un avis ({$validated['rating']}/5).",
                    ['review_id' => $review->id, 'rating' => $validated['rating']],
                );
            }
        }

        return response()->json([
            'message' => $isNew ? 'Review submitted successfully' : 'Review updated successfully',
            'updated' => ! $isNew,
            'review' => $review,
        ]);
    }
}
