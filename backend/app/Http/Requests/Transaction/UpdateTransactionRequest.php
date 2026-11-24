<?php

namespace App\Http\Requests\Transaction;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateTransactionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $userId = $this->user()->id;

        return [
            'category_id' => [
                'sometimes',
                'required',
                'integer',
                Rule::exists('categories', 'id')->where(function ($query) use ($userId) {
                    $query->where('user_id', $userId)->whereNull('deleted_at');
                }),
            ],
            'subscription_id' => [
                'nullable',
                'integer',
                Rule::exists('subscriptions', 'id')->where(function ($query) use ($userId) {
                    $query->where('user_id', $userId)->whereNull('deleted_at');
                }),
            ],
            'amount' => ['sometimes', 'required', 'numeric', 'min:0.01'],
            'type' => ['sometimes', 'required', 'in:income,expense'],
            'description' => ['sometimes', 'required', 'string', 'max:255'],
            'transaction_date' => ['sometimes', 'required', 'date'],
            'subscription_due_date' => ['nullable', 'date'],
            'payment_method' => ['sometimes', 'required', 'string', 'max:50'],
            'notes' => ['nullable', 'string'],
        ];
    }
}
