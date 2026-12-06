<?php
namespace App\Http\Controllers;
use App\Models\{Lapangan, Pelanggan, Pemesanan};
use Illuminate\Database\Eloquent\Model;
use Illuminate\Validation\ValidationException;

class PemesananController extends CrudController {
    protected string $model = Pemesanan::class;
    protected function with(): array { return ['lapangan', 'pelanggan']; }

    protected function rules(): array {
        return [
            'lapangan_id' => 'required|exists:lapangan,id',
            'nama_pelanggan' => 'required|string|max:100',
            'no_hp' => 'required|string|max:20',
            'tanggal' => 'required|date_format:Y-m-d',
            'jam_mulai' => 'required|date_format:H:i',
            'jam_selesai' => 'required|date_format:H:i|after:jam_mulai',
            'dp' => 'required|integer|min:0',
            'status' => 'required|in:otomatis,batal',
        ];
    }

    protected function save(Model $row, array $d): Model {
        $batal = $d['status'] === 'batal';

        // Cek jadwal bentrok pada lapangan & tanggal yang sama
        $bentrok = Pemesanan::where('lapangan_id', $d['lapangan_id'])
            ->where('tanggal', $d['tanggal'])
            ->where('status', '!=', 'batal')
            ->where('id', '!=', $row->id ?? 0)
            ->where('jam_mulai', '<', $d['jam_selesai'])
            ->where('jam_selesai', '>', $d['jam_mulai'])
            ->exists();
        if ($bentrok && !$batal) {
            throw ValidationException::withMessages(['jam_mulai' => 'Jadwal bentrok dengan pemesanan lain']);
        }

        // Total harga dihitung di server: durasi (jam) x harga per jam
        $harga = Lapangan::findOrFail($d['lapangan_id'])->harga_per_jam;
        $jam = (strtotime($d['jam_selesai']) - strtotime($d['jam_mulai'])) / 3600;
        $total = (int) round($jam * $harga);

        if ($d['dp'] > $total) {
            throw ValidationException::withMessages([
                'dp' => 'DP melebihi total harga (Rp ' . number_format($total, 0, ',', '.') . ')',
            ]);
        }
        $d['total_harga'] = $total;

        // Status otomatis dari DP (kecuali dibatalkan)
        $d['status'] = $batal ? 'batal'
            : ($d['dp'] >= $total ? 'lunas' : ($d['dp'] > 0 ? 'dp' : 'menunggu'));

        // Pelanggan: pakai yang sudah ada (nama + no HP sama) atau buat baru
        $p = Pelanggan::firstOrCreate(['nama' => $d['nama_pelanggan'], 'no_hp' => $d['no_hp']]);
        $d['pelanggan_id'] = $p->id;
        unset($d['nama_pelanggan'], $d['no_hp']);

        return parent::save($row, $d);
    }
}
