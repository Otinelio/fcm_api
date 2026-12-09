<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        foreach (['clients', 'restaurants'] as $tableName) {
            Schema::table($tableName, function (Blueprint $table) {
                $table->string('terms_version', 32)->nullable();
                $table->timestamp('terms_accepted_at')->nullable();
                $table->boolean('marketing_opt_in')->default(false);
                $table->timestamp('marketing_opt_in_at')->nullable();
            });
        }
    }

    public function down(): void
    {
        foreach (['clients', 'restaurants'] as $tableName) {
            Schema::table($tableName, function (Blueprint $table) {
                $table->dropColumn([
                    'terms_version',
                    'terms_accepted_at',
                    'marketing_opt_in',
                    'marketing_opt_in_at',
                ]);
            });
        }
    }
};
