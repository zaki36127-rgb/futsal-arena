<?php
namespace Database\Seeders;
use App\Models\{Lapangan, Pelanggan};
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder {
    public function run(): void {
        Lapangan::create(['nama' => 'Lapangan A', 'jenis_lantai' => 'Vinyl', 'harga_per_jam' => 120000]);
        Lapangan::create(['nama' => 'Lapangan B', 'jenis_lantai' => 'Rumput Sintetis', 'harga_per_jam' => 150000]);
        Pelanggan::create(['nama' => 'Budi', 'no_hp' => '081234567890']);
    }
}
