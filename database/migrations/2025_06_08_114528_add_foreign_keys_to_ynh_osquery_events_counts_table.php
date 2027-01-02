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
        Schema::table('ynh_osquery_events_counts', function (Blueprint $table): void {
            $table->foreign(['ynh_server_id'])->references(['id'])->on('ynh_servers')->onUpdate('restrict')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('ynh_osquery_events_counts', function (Blueprint $table): void {
            $table->dropForeign('ynh_osquery_events_counts_ynh_server_id_foreign');
        });
    }
};
