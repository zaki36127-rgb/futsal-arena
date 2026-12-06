<?php
namespace App\Http\Controllers;
use App\Models\Lapangan;

class LapanganController extends CrudController {
    protected string $model = Lapangan::class;
    protected function rules(): array {
        return [
            'nama' => 'required|string|max:100',
            'jenis_lantai' => 'required|string|max:50',
            'harga_per_jam' => 'required|integer|min:0',
        ];
    }
}
