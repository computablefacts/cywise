<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('am_alerts', function (Blueprint $table): void {
            $table->text('ai_remediation_script')->nullable()->after('ai_remediation');
        });
    }

    public function down(): void
    {
        Schema::table('am_alerts', function (Blueprint $table): void {
            $table->dropColumn('ai_remediation_script');
        });
    }
};
