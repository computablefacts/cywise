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
        Schema::table('ynh_users', function (Blueprint $table): void {
            $table->dropForeign(['ynh_server_id']);
        });

        Schema::dropIfExists('ynh_users');
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        //
    }
};
