<?php
namespace App\Http\Controllers;
use App\Models\Pelanggan;

class PelangganController extends CrudController {
    protected string $model = Pelanggan::class;
    protected function rules(): array {
        return [
            'nama' => 'required|string|max:100',
            'no_hp' => 'required|string|max:20',
        ];
    }
}
