<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ReminderResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'subscription_id' => $this->subscription_id,
            'subscription_name' => $this->subscription?->name,
            'subscription_cost' => (float) ($this->subscription?->cost ?? 0),
            'subscription_due_date' => $this->subscription?->next_billing_date ? $this->subscription->next_billing_date->format('Y-m-d') : null,
            'remind_at' => $this->remind_at?->toISOString(),
            'status' => $this->status,
            'sent_at' => $this->sent_at?->toISOString(),
            'read_at' => $this->read_at?->toISOString(),
            'is_read' => $this->read_at !== null,
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
