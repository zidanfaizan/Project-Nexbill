<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('transactions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('category_id')->constrained('categories')->restrictOnDelete();
            $table->foreignId('subscription_id')->nullable()->constrained('subscriptions')->nullOnDelete();
            $table->decimal('amount', 15, 2)->default(0.00);
            $table->enum('type', ['income', 'expense'])->default('expense');
            $table->string('description', 255);
            $table->date('transaction_date');
            $table->date('subscription_due_date')->nullable();
            $table->string('payment_method', 50)->default('Cash');
            $table->text('notes')->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index(['user_id', 'transaction_date']);
            $table->index(['user_id', 'type']);
            // Constraint idempotency: mencegah pencatatan pengeluaran dobel pada siklus jatuh tempo yang sama
            $table->unique(['subscription_id', 'subscription_due_date'], 'uniq_sub_cycle');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('transactions');
    }
};
