import 'api.dart';

enum FieldType { text, number, date, time, select, option }

class Field {
  final String key, label;
  final FieldType type;
  final String? source; // path resource untuk dropdown relasi
  final String? display; // field yang ditampilkan di dropdown
  final String? defaultValue; // nilai awal saat tambah data
  final List<String> options; // pilihan tetap (tipe option)
  final String Function(Json)? initial; // nilai awal saat edit (field turunan)
  const Field(this.key, this.label,
      {this.type = FieldType.text,
      this.source,
      this.display,
      this.defaultValue,
      this.options = const [],
      this.initial});
}

class Resource {
  final String title, path;
  final List<Field> fields;
  final String Function(Json) titleOf, subtitleOf;
  Resource(this.title, this.path, this.fields, this.titleOf, this.subtitleOf);
}

// Format angka jadi Rp 150.000
String rp(dynamic v) =>
    'Rp ${'$v'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

int _n(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
String _namaPel(Json it) => '${it['pelanggan']?['nama'] ?? ''}';
String _hpPel(Json it) => '${it['pelanggan']?['no_hp'] ?? ''}';

final resources = [
  Resource(
    'Lapangan',
    'lapangan',
    const [
      Field('nama', 'Nama Lapangan'),
      Field('jenis_lantai', 'Jenis Lantai'),
      Field('harga_per_jam', 'Harga per Jam', type: FieldType.number),
    ],
    (it) => '${it['nama']}',
    (it) => '${it['jenis_lantai']} • ${rp(it['harga_per_jam'])}/jam',
  ),
  Resource(
    'Pelanggan',
    'pelanggan',
    const [
      Field('nama', 'Nama'),
      Field('no_hp', 'No HP', type: FieldType.number),
    ],
    (it) => '${it['nama']}',
    (it) => '${it['no_hp']}',
  ),
  Resource(
    'Pemesanan',
    'pemesanan',
    const [
      Field('lapangan_id', 'Lapangan',
          type: FieldType.select, source: 'lapangan', display: 'nama'),
      Field('nama_pelanggan', 'Nama Pelanggan', initial: _namaPel),
      Field('no_hp', 'No HP', type: FieldType.number, initial: _hpPel),
      Field('tanggal', 'Tanggal', type: FieldType.date),
      Field('jam_mulai', 'Jam Mulai', type: FieldType.time),
      Field('jam_selesai', 'Jam Selesai', type: FieldType.time),
      Field('dp', 'DP (Rp)', type: FieldType.number, defaultValue: '0'),
      Field('status', 'Status (otomatis dari DP)',
          type: FieldType.option, options: ['otomatis', 'batal']),
    ],
    (it) =>
        '${it['pelanggan']?['nama'] ?? '-'} • ${it['lapangan']?['nama'] ?? '-'}',
    (it) {
      final total = _n(it['total_harga']), dp = _n(it['dp']);
      return '${it['tanggal']}  ${it['jam_mulai']}-${it['jam_selesai']}\n'
          'Total ${rp(total)} • DP ${rp(dp)} • Sisa ${rp(total - dp)}\n'
          'Status: ${it['status']}';
    },
  ),
];
