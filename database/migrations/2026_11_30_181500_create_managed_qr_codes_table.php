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
        Schema::create('managed_qr_codes', function (Blueprint $table) {
            $table->id();
            $table->string('code', 32)->unique();
            $table->string('batch_id', 64)->index();
            $table->string('status', 24)->default('unassigned')->index(); // 'unassigned', 'assigned', 'revoked'
            $table->text('target_url')->nullable();
            $table->foreignId('restaurant_id')->nullable()->constrained('restaurants')->nullOnDelete();
            $table->string('merchant_name')->nullable();
            $table->string('location_label')->nullable();
            $table->text('notes')->nullable();
            $table->string('configured_by_name')->nullable();
            $table->timestamp('configured_at')->nullable();
            $table->unsignedInteger('scan_count')->default(0);
            $table->timestamp('last_scanned_at')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('managed_qr_codes');
    }
};
