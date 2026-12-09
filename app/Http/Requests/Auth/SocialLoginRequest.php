<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class SocialLoginRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return array_merge([
            'provider' => ['required', 'string', 'in:google,apple'],
            'id_token' => ['required', 'string'],
            // Apple envoie parfois le nom uniquement lors de la première connexion
            'name' => ['nullable', 'string', 'max:200'],
            'terms_accepted' => ['sometimes', 'boolean'],
            'terms_version' => ['nullable', 'string', 'max:32'],
            'marketing_opt_in' => ['sometimes', 'boolean'],
        ], UpdateBusinessInfoRequest::prefixedStep1Rules());
    }

    public function messages(): array
    {
        return array_merge([
            'provider.required' => 'Le fournisseur OAuth est obligatoire.',
            'provider.in' => 'Le fournisseur doit être google ou apple.',
            'id_token.required' => 'Le token d\'authentification est obligatoire.',
        ], UpdateBusinessInfoRequest::prefixedStep1Messages());
    }
}
