<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ManagedQrCode;
use App\Models\SuperAdmin;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class QrManagerController extends Controller
{
    private const CODE_ALPHABET = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

    /**
     * Authentification dédiée au gestionnaire de QR codes.
     */
    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $admin = SuperAdmin::where('email', strtolower(trim($validated['email'])))->first();

        if (!$admin || !Hash::check($validated['password'], $admin->password)) {
            return response()->json([
                'message' => 'Identifiants invalides pour l\'espace QR Manager.',
            ], 401);
        }

        $token = $admin->createToken('qr-manager-token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => [
                'id' => $admin->id,
                'name' => $admin->name,
                'email' => $admin->email,
                'role' => $admin->role ?? 'admin',
            ],
        ]);
    }

    /**
     * Liste des QR codes gérés avec filtres et statistiques globales.
     */
    public function index(Request $request): JsonResponse
    {
        $query = ManagedQrCode::query()->latest();

        if ($request->filled('status')) {
            $query->where('status', $request->query('status'));
        }

        if ($request->filled('search')) {
            $search = strtolower(trim($request->query('search')));
            $query->where(function ($q) use ($search) {
                $q->whereRaw('LOWER(code) LIKE ?', ["%{$search}%"])
                  ->orWhereRaw('LOWER(merchant_name) LIKE ?', ["%{$search}%"])
                  ->orWhereRaw('LOWER(location_label) LIKE ?', ["%{$search}%"])
                  ->orWhereRaw('LOWER(target_url) LIKE ?', ["%{$search}%"])
                  ->orWhereRaw('LOWER(batch_id) LIKE ?', ["%{$search}%"]);
            });
        }

        $codes = $query->get();

        // Statistiques globales
        $totalCount = ManagedQrCode::count();
        $unassignedCount = ManagedQrCode::where('status', 'unassigned')->count();
        $assignedCount = ManagedQrCode::where('status', 'assigned')->count();
        $totalScans = (int) ManagedQrCode::sum('scan_count');

        return response()->json([
            'data' => $codes,
            'stats' => [
                'total_count' => $totalCount,
                'unassigned_count' => $unassignedCount,
                'assigned_count' => $assignedCount,
                'total_scans' => $totalScans,
            ],
        ]);
    }

    /**
     * Génération en lot de nouveaux QR codes vierges.
     */
    public function generateBatch(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'count' => ['required', 'integer', 'min:1', 'max:200'],
            'batch_id' => ['required', 'string', 'max:64'],
            'notes' => ['nullable', 'string', 'max:500'],
        ]);

        $count = (int) $validated['count'];
        $batchId = strtoupper(trim($validated['batch_id']));
        $notes = $validated['notes'] ?? null;

        $created = [];
        $existingCodes = ManagedQrCode::pluck('code')->map(fn ($c) => strtoupper($c))->flip()->toArray();

        for ($i = 0; $i < $count; $i++) {
            do {
                $code = $this->generateUniqueShortCode();
            } while (isset($existingCodes[$code]));

            $existingCodes[$code] = true;

            $qr = ManagedQrCode::create([
                'code' => $code,
                'batch_id' => $batchId,
                'status' => 'unassigned',
                'notes' => $notes,
            ]);

            $created[] = $qr;
        }

        return response()->json([
            'message' => "{$count} QR codes générés avec succès pour le lot {$batchId}.",
            'batch_id' => $batchId,
            'count' => $count,
            'data' => $created,
        ], 201);
    }

    /**
     * Association d'une URL cible à un QR code (onboarding terrain).
     */
    public function assign(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'code' => ['required', 'string'],
            'target_url' => ['required', 'string'],
            'restaurant_id' => ['nullable', 'integer', 'exists:restaurants,id'],
            'merchant_name' => ['nullable', 'string', 'max:255'],
            'location_label' => ['nullable', 'string', 'max:255'],
            'notes' => ['nullable', 'string', 'max:500'],
        ]);

        $code = $this->normalizeCode($validated['code']);
        $targetUrl = $this->formatUrl($validated['target_url']);

        $qr = ManagedQrCode::whereRaw('UPPER(code) = ?', [$code])->first();

        $user = $request->user();
        $configuredByName = $user ? $user->name : 'Admin QR';

        if (!$qr) {
            $qr = ManagedQrCode::create([
                'code' => $code,
                'batch_id' => 'LOT-TERRAIN-' . date('Ymd'),
                'status' => 'assigned',
                'target_url' => $targetUrl,
                'restaurant_id' => $validated['restaurant_id'] ?? null,
                'merchant_name' => $validated['merchant_name'] ?? null,
                'location_label' => $validated['location_label'] ?? null,
                'notes' => $validated['notes'] ?? null,
                'configured_by_name' => $configuredByName,
                'configured_at' => now(),
            ]);
        } else {
            $qr->update([
                'status' => 'assigned',
                'target_url' => $targetUrl,
                'restaurant_id' => $validated['restaurant_id'] ?? $qr->restaurant_id,
                'merchant_name' => $validated['merchant_name'] ?? $qr->merchant_name,
                'location_label' => $validated['location_label'] ?? $qr->location_label,
                'notes' => $validated['notes'] ?? $qr->notes,
                'configured_by_name' => $configuredByName,
                'configured_at' => now(),
            ]);
        }

        return response()->json([
            'message' => "QR Code {$qr->code} configuré avec succès !",
            'data' => $qr->fresh(),
        ]);
    }

    /**
     * Consultation d'un QR code par son code court.
     */
    public function show(Request $request, string $code): JsonResponse
    {
        $clean = $this->normalizeCode($code);
        $qr = ManagedQrCode::whereRaw('UPPER(code) = ?', [$clean])->first();

        if (!$qr) {
            return response()->json([
                'message' => 'QR Code non trouvé.',
                'code' => $clean,
            ], 404);
        }

        if ($request->boolean('track') && $qr->isConfigured()) {
            $qr->recordScan();
            $qr->refresh();
        }

        return response()->json([
            'data' => $qr,
        ]);
    }

    /**
     * Modification du statut (révocation ou réactivation).
     */
    public function updateStatus(Request $request, string $code): JsonResponse
    {
        $validated = $request->validate([
            'status' => ['required', 'string', 'in:unassigned,assigned,revoked'],
        ]);

        $clean = $this->normalizeCode($code);
        $qr = ManagedQrCode::whereRaw('UPPER(code) = ?', [$clean])->firstOrFail();

        $qr->update([
            'status' => $validated['status'],
        ]);

        return response()->json([
            'message' => "Statut du QR code {$qr->code} mis à jour ({$qr->status}).",
            'data' => $qr,
        ]);
    }

    /**
     * Redirection HTTP 302 publique lors d'un scan du QR code.
     */
    public function redirect(string $code): RedirectResponse
    {
        $clean = $this->normalizeCode($code);
        $qr = ManagedQrCode::whereRaw('UPPER(code) = ?', [$clean])->first();

        // Si le code n'est pas encore configuré ou non trouvé, on redirige directement vers l'app client
        if (! $qr || ! $qr->isConfigured()) {
            $clientUrl = rtrim((string) config('app.client_url', 'https://miva-fid-client.vercel.app'), '/');

            return redirect()->away($clientUrl);
        }

        // Incrémentation du scan
        $qr->recordScan();

        // Redirection 302 immédiate
        return redirect()->away($qr->target_url, 302);
    }

    private function generateUniqueShortCode(): string
    {
        $alphabet = self::CODE_ALPHABET;
        $len = strlen($alphabet);
        $code = 'MVF-';
        for ($i = 0; $i < 4; $i++) {
            $code .= $alphabet[random_int(0, $len - 1)];
        }
        return $code;
    }

    private function normalizeCode(string $raw): string
    {
        $code = strtoupper(trim($raw));
        if (str_contains($code, '/Q/')) {
            $parts = explode('/Q/', $code);
            $code = explode('?', end($parts))[0];
        }
        if (!str_starts_with($code, 'MVF-')) {
            $code = 'MVF-' . $code;
        }
        return $code;
    }

    private function formatUrl(string $url): string
    {
        $trimmed = trim($url);
        if (!str_starts_with($trimmed, 'http://') && !str_starts_with($trimmed, 'https://')) {
            $trimmed = 'https://' . $trimmed;
        }
        return $trimmed;
    }
}
