<?php

namespace App\Http\Requests\Subscription;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreSubscriptionRequest extends FormRequest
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
                'required',
                'integer',
                Rule::exists('categories', 'id')->where(function ($query) use ($userId) {
                    $query->where('user_id', $userId)->whereNull('deleted_at');
                }),
            ],
            'name' => ['required', 'string', 'max:150'],
            'cost' => ['required', 'numeric', 'min:0.01'],
            'billing_cycle' => ['required', 'in:weekly,monthly,quarterly,yearly'],
            'start_date' => ['required', 'date'],
            'next_billing_date' => ['nullable', 'date'],
            'reminder_days_before' => ['nullable', 'integer', 'min:0', 'max:30'],
            'auto_renew' => ['nullable', 'boolean'],
            'status' => ['nullable', 'in:active,paused,cancelled'],
            'notes' => ['nullable', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'category_id.required' => 'Kategori langganan wajib dipilih.',
            'category_id.exists' => 'Kategori tidak valid atau bukan milik Anda.',
            'name.required' => 'Nama layanan langganan wajib diisi.',
            'cost.required' => 'Biaya langganan wajib diisi.',
            'cost.min' => 'Biaya langganan minimal 0.01.',
            'billing_cycle.required' => 'Siklus penagihan wajib dipilih.',
            'billing_cycle.in' => 'Siklus penagihan harus weekly, monthly, quarterly, atau yearly.',
            'start_date.required' => 'Tanggal mulai berlangganan wajib diisi.',
        ];
    }
}
