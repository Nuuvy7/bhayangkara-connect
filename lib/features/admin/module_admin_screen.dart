import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';

/// Buat modul Akademi Bhayangkara (artikel teks langsung).
class ModuleAdminScreen extends ConsumerStatefulWidget {
  const ModuleAdminScreen({super.key});

  @override
  ConsumerState<ModuleAdminScreen> createState() => _ModuleAdminScreenState();
}

class _ModuleAdminScreenState extends ConsumerState<ModuleAdminScreen> {
  final _judulC = TextEditingController();
  final _deskC = TextEditingController();
  final _kontenC = TextEditingController();
  String _kategori = 'kepramukaan';
  String _format = 'artikel';
  int _poin = 10;
  bool _kirim = false;

  static const _kategoriList = [
    'kepramukaan', 'lantanas', 'tibmas', 'p2b', 'tptkp',
  ];

  Future<void> _submit() async {
    if (_judulC.text.isEmpty || _kontenC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Judul dan konten wajib diisi.')));
      return;
    }
    setState(() => _kirim = true);
    try {
      await buatModul(
        judul: _judulC.text.trim(),
        kategori: _kategori,
        format: _format,
        deskripsi: _deskC.text.trim(),
        konten: _kontenC.text.trim(),
        poin: _poin,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modul diterbitkan ke anggota.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Gagal menerbitkan modul.'),
          backgroundColor: AppColors.danger));
    }
    if (mounted) setState(() => _kirim = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Modul Akademi Baru')),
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
                    decoration: const InputDecoration(labelText: 'Judul Modul *'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _kategori,
                          decoration: const InputDecoration(labelText: 'Kategori'),
                          items: _kategoriList
                              .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                              .toList(),
                          onChanged: (v) => setState(() => _kategori = v!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _format,
                          decoration: const InputDecoration(labelText: 'Format'),
                          items: const [
                            DropdownMenuItem(value: 'artikel', child: Text('Artikel')),
                            DropdownMenuItem(value: 'video', child: Text('Video')),
                            DropdownMenuItem(value: 'tautan', child: Text('Tautan')),
                          ],
                          onChanged: (v) => setState(() => _format = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _deskC,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Deskripsi singkat'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _kontenC,
                    maxLines: 10,
                    decoration: const InputDecoration(
                        labelText: 'Konten Materi (artikel) *'),
                  ),
                  Row(
                    children: [
                      const Text('Poin reward:', style: TextStyle(fontSize: 13.5)),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => _poin -= 5),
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
            onPressed: _kirim ? null : _submit,
            child: _kirim
                ? const SizedBox(
                    height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                : const Text('Terbitkan Modul'),
          ),
        ],
      ),
    );
  }
}
