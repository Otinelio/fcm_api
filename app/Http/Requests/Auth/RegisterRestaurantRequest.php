<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRestaurantRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return array_merge([
            'email' => ['required', 'email', 'max:255', 'unique:restaurants,email'],
            'password' => ['required', 'string', 'min:8'],
            'terms_accepted' => ['sometimes', 'boolean'],
            'terms_version' => ['nullable', 'string', 'max:32'],
            'marketing_opt_in' => ['sometimes', 'boolean'],
        ], UpdateBusinessInfoRequest::prefixedStep1Rules());
    }

    public function messages(): array
    {
        return array_merge([
            'email.required' => 'L\'adresse email est obligatoire.',
            'email.email' => 'L\'adresse email n\'est pas valide.',
            'email.unique' => 'Un compte existe déjà avec cette adresse email.',
            'password.required' => 'Le mot de passe est obligatoire.',
            'password.min' => 'Le mot de passe doit contenir au moins 8 caractères.',
        ], UpdateBusinessInfoRequest::prefixedStep1Messages());
    }
}
