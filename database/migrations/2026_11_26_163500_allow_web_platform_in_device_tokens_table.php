<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        $driver = DB::getDriverName();

        if ($driver === 'pgsql') {
            DB::statement('ALTER TABLE device_tokens DROP CONSTRAINT IF EXISTS device_tokens_platform_check');
            DB::statement("ALTER TABLE device_tokens ADD CONSTRAINT device_tokens_platform_check CHECK (platform IS NULL OR platform IN ('android', 'ios', 'web'))");
            DB::statement('ALTER TABLE device_tokens ALTER COLUMN token TYPE VARCHAR(500)');
        } elseif (in_array($driver, ['mysql', 'mariadb'], true)) {
            DB::statement("ALTER TABLE device_tokens MODIFY COLUMN platform ENUM('android', 'ios', 'web') NULL");
            DB::statement('ALTER TABLE device_tokens MODIFY COLUMN token VARCHAR(500) NOT NULL');
        } elseif ($driver === 'sqlite') {
            Schema::table('device_tokens', function ($table) {
                $table->string('platform', 20)->nullable()->change();
                $table->string('token', 500)->change();
            });
        }
    }

    public function down(): void
    {
        $driver = DB::getDriverName();

        if ($driver === 'pgsql') {
            DB::statement("UPDATE device_tokens SET platform = NULL WHERE platform = 'web'");
            DB::statement('ALTER TABLE device_tokens DROP CONSTRAINT IF EXISTS device_tokens_platform_check');
            DB::statement("ALTER TABLE device_tokens ADD CONSTRAINT device_tokens_platform_check CHECK (platform IS NULL OR platform IN ('android', 'ios'))");
            DB::statement('ALTER TABLE device_tokens ALTER COLUMN token TYPE VARCHAR(255)');
        } elseif (in_array($driver, ['mysql', 'mariadb'], true)) {
            DB::statement("UPDATE device_tokens SET platform = NULL WHERE platform = 'web'");
            DB::statement("ALTER TABLE device_tokens MODIFY COLUMN platform ENUM('android', 'ios') NULL");
            DB::statement('ALTER TABLE device_tokens MODIFY COLUMN token VARCHAR(255) NOT NULL');
        }
    }
};
