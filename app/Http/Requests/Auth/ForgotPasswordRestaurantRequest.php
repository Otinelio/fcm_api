<?php

namespace App\Http\Requests\Auth;

use App\Services\Phone\PhoneParser;
use Illuminate\Foundation\Http\FormRequest;

class ForgotPasswordRestaurantRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation()
    {
        if ($this->has('email') && is_string($this->email)) {
            $this->merge(['email' => mb_strtolower(trim($this->email))]);
        }

        if ($this->has('phone') && ! empty($this->phone)) {
            $parser = app(PhoneParser::class);
            $normalized = $parser->normalize($this->phone);
            if ($normalized) {
                $this->merge(['phone' => $normalized]);
            }
        }
    }

    public function rules(): array
    {
        return [
            'phone' => ['required_without:email', 'string', 'phone:AUTO,INTERNATIONAL'],
            'email' => ['required_without:phone', 'email'],
        ];
    }

    public function messages(): array
    {
        return [
            'phone.exists' => 'Aucun compte n\'est associé à ce numéro.',
            'phone.phone' => 'Le numéro de téléphone n\'est pas valide.',
            'email.exists' => 'Aucun compte n\'est associé à cette adresse email.',
            'phone.required_without' => 'Veuillez renseigner votre numéro de téléphone ou votre email.',
            'email.required_without' => 'Veuillez renseigner votre email ou votre numéro de téléphone.',
        ];
    }
}
