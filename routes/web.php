<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::redirect(
    '/login',
    '/'.ltrim((string) config('services.filament.path', 'miva-hq-9x4k'), '/').'/login'
)->name('login');



// QR codes marchands à scanner pour tester le flux "rejoindre" — jamais
// exposé hors local (les qr_token permettent de rejoindre n'importe quel
// restaurant, à ne pas divulguer en prod).
// Redirection directe vers les réseaux sociaux des établissements
Route::get('/r/{identifier}/{platform}', [\App\Http\Controllers\SocialRedirectController::class, 'redirect'])
    ->name('social.redirect');

// Redirection HTTP 302 instantanée pour les QR codes pré-imprimés
Route::get('/q/{code}', [\App\Http\Controllers\Api\QrManagerController::class, 'redirect'])
    ->name('qr.redirect');

