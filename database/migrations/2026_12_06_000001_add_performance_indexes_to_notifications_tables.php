<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('notification_campaigns', function (Blueprint $table) {
            $table->index(['restaurant_id', 'archived_at', 'created_at'], 'nc_rest_arch_created_idx');
        });

        Schema::table('notification_logs', function (Blueprint $table) {
            $table->index(['notification_campaign_id', 'status'], 'nl_campaign_status_idx');
        });

        Schema::table('notifications', function (Blueprint $table) {
            $table->index(['notifiable_type', 'notifiable_id', 'read_at', 'created_at'], 'notif_notifiable_read_created_idx');
        });
    }

    public function down(): void
    {
        Schema::table('notification_campaigns', function (Blueprint $table) {
            $table->dropIndex('nc_rest_arch_created_idx');
        });

        Schema::table('notification_logs', function (Blueprint $table) {
            $table->dropIndex('nl_campaign_status_idx');
        });

        Schema::table('notifications', function (Blueprint $table) {
            $table->dropIndex('notif_notifiable_read_created_idx');
        });
    }
};
