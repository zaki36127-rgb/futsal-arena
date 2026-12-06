<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void {
        Schema::create('lapangan', function (Blueprint $t) {
            $t->id();
            $t->string('nama');
            $t->string('jenis_lantai');
            $t->unsignedInteger('harga_per_jam');
            $t->timestamps();
        });
        Schema::create('pelanggan', function (Blueprint $t) {
            $t->id();
            $t->string('nama');
            $t->string('no_hp');
            $t->timestamps();
        });
        Schema::create('pemesanan', function (Blueprint $t) {
            $t->id();
            $t->foreignId('lapangan_id')->constrained('lapangan')->cascadeOnDelete();
            $t->foreignId('pelanggan_id')->constrained('pelanggan')->cascadeOnDelete();
            $t->date('tanggal');
            $t->string('jam_mulai', 5);
            $t->string('jam_selesai', 5);
            $t->unsignedInteger('total_harga')->default(0);
            $t->string('status')->default('menunggu');
            $t->timestamps();
        });
    }
    public function down(): void {
        Schema::dropIfExists('pemesanan');
        Schema::dropIfExists('pelanggan');
        Schema::dropIfExists('lapangan');
    }
};
