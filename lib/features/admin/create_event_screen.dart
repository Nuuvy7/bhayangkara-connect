import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/event_service.dart';

/// Form buat kegiatan baru — hanya pengurus (validasi server via RLS).
class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _judulC = TextEditingController();
  final _deskC = TextEditingController();
  final _lokasiC = TextEditingController();
  String _tipe = 'latihan_rutin';
  DateTime _mulai = DateTime.now().add(const Duration(days: 7));
  DateTime _selesai = DateTime.now().add(const Duration(days: 7, hours: 2));
  int _poin = 10;
  int? _kuota;
  bool _simpan = false;

  static const _tipeList = {
    'latihan_rutin': 'Latihan Rutin',
    'kegiatan': 'Acara Khusus',
    'rapat': 'Rapat',
    'sosialisasi': 'Sosialisasi',
    'pelatihan': 'Pelatihan',
  };

  Future<void> _pilihTanggal(bool isMulai) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isMulai ? _mulai : _selesai,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(isMulai ? _mulai : _selesai),
    );
    if (t == null) return;
    setState(() {
      if (isMulai) {
        _mulai = DateTime(d.year, d.month, d.day, t.hour, t.minute);
        if (_selesai.isBefore(_mulai)) {
          _selesai = _mulai.add(const Duration(hours: 2));
        }
      } else {
        _selesai = DateTime(d.year, d.month, d.day, t.hour, t.minute);
      }
    });
  }

  Future<void> _submit() async {
    if (_judulC.text.isEmpty || _lokasiC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Judul dan lokasi wajib diisi.')));
      return;
    }
    setState(() => _simpan = true);
    try {
      final id = await EventService.buatKegiatan(
        judul: _judulC.text.trim(),
        deskripsi: _deskC.text.trim(),
        tipe: _tipe,
        lokasi: _lokasiC.text.trim(),
        mulai: _mulai,
        selesai: _selesai,
        poinReward: _poin,
        kuota: _kuota,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Kegiatan "$_judulC.text" berhasil dibuat.'),
        backgroundColor: AppColors.success,
      ));
      Navigator.pop(context, id);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal membuat kegiatan — pastikan akunmu pengurus.'),
        backgroundColor: AppColors.danger,
      ));
    }
    if (mounted) setState(() => _simpan = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Kegiatan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _judulC,
                    decoration: const InputDecoration(labelText: 'Judul Kegiatan *'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _tipe,
                    decoration: const InputDecoration(labelText: 'Jenis'),
                    items: _tipeList.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) => setState(() => _tipe = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _lokasiC,
                    decoration: const InputDecoration(labelText: 'Lokasi *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _deskC,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined, color: AppColors.navy),
                    title: const Text('Waktu Mulai', style: TextStyle(fontSize: 14)),
                    subtitle: Text(
                        '${_mulai.day}/${_mulai.month}/${_mulai.year} • ${_mulai.hour.toString().padLeft(2, '0')}.${_mulai.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 13)),
                    trailing: const Icon(Icons.edit_outlined, size: 18),
                    onTap: () => _pilihTanggal(true),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_available_outlined, color: AppColors.navy),
                    title: const Text('Waktu Selesai', style: TextStyle(fontSize: 14)),
                    subtitle: Text(
                        '${_selesai.day}/${_selesai.month}/${_selesai.year} • ${_selesai.hour.toString().padLeft(2, '0')}.${_selesai.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontSize: 13)),
                    trailing: const Icon(Icons.edit_outlined, size: 18),
                    onTap: () => _pilihTanggal(false),
                  ),
                  Row(
                    children: [
                      const Text('Saka Point:', style: TextStyle(fontSize: 13.5)),
                      const Spacer(),
                      IconButton(
                        onPressed: _poin > 0 ? () => setState(() => _poin -= 5) : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$_poin', style: const TextStyle(fontWeight: FontWeight.w800)),
                      IconButton(
                        onPressed: () => setState(() => _poin += 5),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _simpan ? null : _submit,
            child: _simpan
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                : const Text('Simpan Kegiatan'),
          ),
        ],
      ),
    );
  }
}
