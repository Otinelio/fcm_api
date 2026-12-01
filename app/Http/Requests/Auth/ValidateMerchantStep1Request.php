<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class ValidateMerchantStep1Request extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return UpdateBusinessInfoRequest::step1Rules();
    }

    public function messages(): array
    {
        return UpdateBusinessInfoRequest::step1Messages();
    }
}
