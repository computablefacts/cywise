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
        Schema::table('am_alerts', function (Blueprint $table): void {
            $table->boolean('false_positive')->default(false)->after('ai_remediation')->index();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('am_alerts', function (Blueprint $table): void {
            $table->dropColumn('false_positive');
        });
    }
};
