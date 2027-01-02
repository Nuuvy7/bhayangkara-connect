import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';

/// Terbitkan pengumuman resmi (insert terproteksi RLS pengurus).
class AnnouncementAdminScreen extends ConsumerStatefulWidget {
  const AnnouncementAdminScreen({super.key});

  @override
  ConsumerState<AnnouncementAdminScreen> createState() =>
      _AnnouncementAdminScreenState();
}

class _AnnouncementAdminScreenState
    extends ConsumerState<AnnouncementAdminScreen> {
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();
  bool _pin = false;
  bool _kirim = false;

  Future<void> _submit() async {
    if (_judulC.text.isEmpty || _isiC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Judul dan isi wajib diisi.')));
      return;
    }
    setState(() => _kirim = true);
    try {
      await kirimPengumuman(
          judul: _judulC.text.trim(), isi: _isiC.text.trim(), pin: _pin);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengumuman diterbitkan.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Gagal menerbitkan pengumuman.'),
          backgroundColor: AppColors.danger));
    }
    if (mounted) setState(() => _kirim = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengumuman Baru')),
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
                    decoration: const InputDecoration(labelText: 'Judul *'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _isiC,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Isi *'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Sematkan di atas',
                        style: TextStyle(fontSize: 13.5)),
                    value: _pin,
                    activeColor: AppColors.navy,
                    onChanged: (v) => setState(() => _pin = v),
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
                : const Text('Terbitkan'),
          ),
        ],
      ),
    );
  }
}
