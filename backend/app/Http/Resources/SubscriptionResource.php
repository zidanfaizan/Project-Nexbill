<?php

namespace App\Http\Resources;

use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SubscriptionResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $cost = (float) $this->cost;
        $monthlyCost = match ($this->billing_cycle) {
            'weekly' => round($cost * 52 / 12, 2),
            'quarterly' => round($cost / 3, 2),
            'yearly' => round($cost / 12, 2),
            default => $cost,
        };

        $daysRemaining = null;
        if ($this->next_billing_date) {
            $today = Carbon::today();
            $dueDate = Carbon::parse($this->next_billing_date)->startOfDay();
            $daysRemaining = (int) $today->diffInDays($dueDate, false);
        }

        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'category_id' => $this->category_id,
            'name' => $this->name,
            'cost' => $cost,
            'billing_cycle' => $this->billing_cycle,
            'normalized_monthly_cost' => $monthlyCost,
            'start_date' => $this->start_date ? $this->start_date->format('Y-m-d') : null,
            'next_billing_date' => $this->next_billing_date ? $this->next_billing_date->format('Y-m-d') : null,
            'days_remaining' => $daysRemaining,
            'reminder_days_before' => (int) $this->reminder_days_before,
            'auto_renew' => (bool) $this->auto_renew,
            'status' => $this->status,
            'notes' => $this->notes,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
