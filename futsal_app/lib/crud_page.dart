import 'package:flutter/material.dart';
import 'api.dart';
import 'resources.dart';
import 'theme.dart';

int toInt(dynamic v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class CrudPage extends StatefulWidget {
  final Resource r;
  const CrudPage(this.r, {super.key});
  @override
  State<CrudPage> createState() => _CrudPageState();
}

class _CrudPageState extends State<CrudPage> {
  late final Api api = Api(widget.r.path);
  Resource get r => widget.r;
  List<Json> items = [];
  bool loading = true;
  String? error;

  bool get isBooking => r.path == 'pemesanan';

  IconData get icon {
    switch (r.path) {
      case 'lapangan':
        return Icons.stadium;
      case 'pelanggan':
        return Icons.groups;
      default:
        return Icons.event_available;
    }
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  void msg(String s) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  }

  // READ: loading, error, dan empty state ditangani di content()
  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      items = await api.list();
    } catch (e) {
      error = errMsg(e);
    }
    if (mounted) setState(() => loading = false);
  }

  // CREATE / UPDATE (item null = tambah)
  Future<void> form([Json? item]) async {
    final opts = <String, List<Json>>{};
    try {
      for (final f in r.fields.where((f) => f.type == FieldType.select)) {
        opts[f.key] = await Api(f.source!).list();
        if (opts[f.key]!.isEmpty) {
          msg('Isi data ${f.label} terlebih dahulu');
          return;
        }
      }
    } catch (e) {
      msg(errMsg(e));
      return;
    }
    if (!mounted) return;
    final data = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => FormDialog(r: r, item: item, opts: opts),
    );
    if (data == null) return;
    try {
      await api.save(data, id: item?['id']);
      msg('Berhasil disimpan');
      load();
    } catch (e) {
      msg(errMsg(e)); // contoh: "Jadwal bentrok dengan pemesanan lain"
    }
  }

  // DELETE dengan konfirmasi
  Future<void> hapus(Json item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('HAPUS DATA?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text('Data yang dihapus tidak bisa dikembalikan.\nData terkait ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await api.remove(item['id']);
      msg('Data dihapus');
      load();
    } catch (e) {
      msg(errMsg(e));
    }
  }

  // ---------- TAMPILAN ----------

  Widget header() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0E3B22), AppColors.bg],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.lime,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: Colors.black, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('FUTSAL ARENA',
                style: TextStyle(
                    color: AppColors.lime,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5)),
            Text(r.title.toUpperCase(),
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic)),
          ]),
        ),
        if (!loading && error == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${items.length} DATA',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
      ]),
    );
  }

  Widget statTile(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    color: AppColors.lime, fontSize: 18, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
    );
  }

  // Ringkasan khusus tab Pemesanan (pemesanan batal tidak dihitung)
  Widget stats() {
    final aktif = items.where((e) => e['status'] != 'batal').toList();
    final dp = aktif.fold<int>(0, (s, e) => s + toInt(e['dp']));
    final total = aktif.fold<int>(0, (s, e) => s + toInt(e['total_harga']));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(children: [
        statTile('BOOKING', '${aktif.length}'),
        const SizedBox(width: 10),
        statTile('DP MASUK', rp(dp)),
        const SizedBox(width: 10),
        statTile('SISA', rp(total - dp)),
      ]),
    );
  }

  Widget statusChip(String s) {
    final color = s == 'lunas'
        ? AppColors.green
        : s == 'dp'
            ? AppColors.amber
            : s == 'batal'
                ? AppColors.danger
                : AppColors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(s.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
    );
  }

  Widget dateBadge(Json it) {
    final d = DateTime.tryParse('${it['tanggal']}'.split('T').first);
    const bulan = ['JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN', 'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES'];
    return Container(
      width: 56,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(14),
      ),
      child: d == null
          ? const Icon(Icons.event, color: Colors.black)
          : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${d.day}',
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      height: 1)),
              Text(bulan[d.month - 1],
                  style: const TextStyle(
                      color: Colors.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1)),
            ]),
    );
  }

  Widget iconBadge() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.lime.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppColors.lime),
    );
  }

  Widget bookingInfo(Json it) {
    final total = toInt(it['total_harga']);
    final dp = toInt(it['dp']);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${it['pelanggan']?['nama'] ?? '-'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text('${it['lapangan']?['nama'] ?? '-'} • ${it['jam_mulai']}-${it['jam_selesai']}',
          style: const TextStyle(color: AppColors.muted, fontSize: 13)),
      const SizedBox(height: 2),
      Text('Total ${rp(total)}  •  DP ${rp(dp)}',
          style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      const SizedBox(height: 8),
      Row(children: [
        statusChip('${it['status']}'),
        const SizedBox(width: 10),
        Flexible(
          child: Text('Sisa ${rp(total - dp)}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        ),
      ]),
    ]);
  }

  Widget basicInfo(Json it) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(r.titleOf(it),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(r.subtitleOf(it),
          style: const TextStyle(color: AppColors.muted, fontSize: 13)),
    ]);
  }

  Widget card(Json it) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => form(it),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(children: [
              isBooking ? dateBadge(it) : iconBadge(),
              const SizedBox(width: 14),
              Expanded(child: isBooking ? bookingInfo(it) : basicInfo(it)),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                onPressed: () => hapus(it),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget stateView(IconData ic, String text, {bool retry = false}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, size: 64, color: AppColors.muted),
          const SizedBox(height: 16),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 15)),
          if (retry) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: load, child: const Text('COBA LAGI')),
          ],
        ]),
      ),
    );
  }

  Widget content() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return stateView(Icons.cloud_off, error!, retry: true);
    if (items.isEmpty) {
      return stateView(Icons.sports_soccer, 'Belum ada data\nTekan TAMBAH untuk memulai');
    }
    return RefreshIndicator(
      onRefresh: load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: items.length,
        itemBuilder: (_, i) => card(items[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        header(),
        if (isBooking && !loading && error == null && items.isNotEmpty) stats(),
        Expanded(child: content()),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.lime,
        foregroundColor: Colors.black,
        onPressed: () => form(),
        icon: const Icon(Icons.add),
        label: const Text('TAMBAH',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
      ),
    );
  }
}

// Dialog form: memiliki controller sendiri & dibersihkan di dispose()
class FormDialog extends StatefulWidget {
  final Resource r;
  final Json? item;
  final Map<String, List<Json>> opts;
  const FormDialog({super.key, required this.r, this.item, required this.opts});
  @override
  State<FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<FormDialog> {
  late final Map<String, TextEditingController> ctrl;
  String? error;

  // Nilai awal field: dari data yang diedit, atau nilai default
  String initialText(Field f) {
    final it = widget.item;
    if (it != null) {
      final v = f.initial != null ? f.initial!(it) : it[f.key]?.toString();
      if (f.type == FieldType.option && !f.options.contains(v)) {
        return f.options.first;
      }
      if (v != null) {
        return f.type == FieldType.date ? v.split('T').first : v;
      }
    }
    return f.defaultValue ?? (f.type == FieldType.option ? f.options.first : '');
  }

  @override
  void initState() {
    super.initState();
    ctrl = {
      for (final f in widget.r.fields)
        f.key: TextEditingController(text: initialText(f))
    };
  }

  @override
  void dispose() {
    for (final c in ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  void submit() {
    final data = {for (final e in ctrl.entries) e.key: e.value.text.trim()};
    final kosong = widget.r.fields.where((f) => data[f.key]!.isEmpty).map((f) => f.label);
    if (kosong.isNotEmpty) {
      setState(() => error = 'Wajib diisi: ${kosong.join(', ')}');
      return;
    }
    Navigator.pop(context, data);
  }

  InputDecoration deco(String label, {IconData? suffix}) {
    return InputDecoration(
      labelText: label,
      suffixIcon: suffix == null ? null : Icon(suffix, size: 18, color: AppColors.muted),
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lime),
      ),
    );
  }

  Widget input(Field f) {
    final c = ctrl[f.key]!;
    switch (f.type) {
      case FieldType.select:
        final list = widget.opts[f.key]!;
        return DropdownButtonFormField<String>(
          initialValue: list.any((o) => '${o['id']}' == c.text) ? c.text : null,
          dropdownColor: AppColors.card,
          decoration: deco(f.label),
          items: [
            for (final o in list)
              DropdownMenuItem(value: '${o['id']}', child: Text('${o[f.display]}'))
          ],
          onChanged: (v) => c.text = v ?? '',
        );
      case FieldType.option:
        return DropdownButtonFormField<String>(
          initialValue: c.text,
          dropdownColor: AppColors.card,
          decoration: deco(f.label),
          items: [for (final o in f.options) DropdownMenuItem(value: o, child: Text(o))],
          onChanged: (v) => c.text = v ?? '',
        );
      case FieldType.date:
        return TextField(
          controller: c,
          readOnly: true,
          decoration: deco(f.label, suffix: Icons.calendar_today),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: DateTime.tryParse(c.text) ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (d != null) c.text = d.toIso8601String().substring(0, 10);
          },
        );
      case FieldType.time:
        return TextField(
          controller: c,
          readOnly: true,
          decoration: deco(f.label, suffix: Icons.access_time),
          onTap: () async {
            var initial = TimeOfDay.now();
            final p = c.text.split(':');
            if (p.length == 2) {
              initial = TimeOfDay(
                  hour: int.tryParse(p[0]) ?? 0, minute: int.tryParse(p[1]) ?? 0);
            }
            final t = await showTimePicker(context: context, initialTime: initial);
            if (t != null) {
              c.text =
                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
            }
          },
        );
      case FieldType.number:
        return TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: deco(f.label),
        );
      case FieldType.text:
        return TextField(controller: c, decoration: deco(f.label));
    }
  }

  @override
  Widget build(BuildContext context) {
    final judul = widget.item == null ? 'TAMBAH' : 'UBAH';
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('$judul ${widget.r.title.toUpperCase()}',
          style: const TextStyle(fontWeight: FontWeight.w900, fontStyle: FontStyle.italic)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 4),
          for (final f in widget.r.fields)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: input(f)),
          if (error != null)
            Text(error!, style: const TextStyle(color: AppColors.danger)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: submit, child: const Text('SIMPAN')),
      ],
    );
  }
}
