<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::table('pemesanan', function (Blueprint $t) {
            $t->unsignedInteger('dp')->default(0);
        });
    }
    public function down(): void {
        Schema::table('pemesanan', function (Blueprint $t) {
            $t->dropColumn('dp');
        });
    }
};
