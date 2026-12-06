<?php
use App\Http\Controllers\{LapanganController, PelangganController, PemesananController};
use Illuminate\Support\Facades\Route;

Route::apiResource('lapangan', LapanganController::class)->parameters(['lapangan' => 'id']);
Route::apiResource('pelanggan', PelangganController::class)->parameters(['pelanggan' => 'id']);
Route::apiResource('pemesanan', PemesananController::class)->parameters(['pemesanan' => 'id']);
