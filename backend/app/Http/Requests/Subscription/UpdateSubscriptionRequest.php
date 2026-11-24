<?php

namespace App\Http\Requests\Subscription;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateSubscriptionRequest extends FormRequest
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
            'name' => ['sometimes', 'required', 'string', 'max:150'],
            'cost' => ['sometimes', 'required', 'numeric', 'min:0.01'],
            'billing_cycle' => ['sometimes', 'required', 'in:weekly,monthly,quarterly,yearly'],
            'start_date' => ['sometimes', 'required', 'date'],
            'next_billing_date' => ['nullable', 'date'],
            'reminder_days_before' => ['nullable', 'integer', 'min:0', 'max:30'],
            'auto_renew' => ['nullable', 'boolean'],
            'status' => ['nullable', 'in:active,paused,cancelled'],
            'notes' => ['nullable', 'string'],
        ];
    }
}
