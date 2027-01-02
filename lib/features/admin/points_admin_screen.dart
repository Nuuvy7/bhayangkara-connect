import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';

/// Beri/koreksi Saka Point via RPC (audit log otomatis di server).
class PointsAdminScreen extends ConsumerStatefulWidget {
  const PointsAdminScreen({super.key});

  @override
  ConsumerState<PointsAdminScreen> createState() => _PointsAdminScreenState();
}

class _PointsAdminScreenState extends ConsumerState<PointsAdminScreen> {
  String? _userId;
  int _poin = 10;
  final _ketC = TextEditingController();
  bool _kirim = false;

  Future<void> _submit() async {
    if (_userId == null || _ketC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pilih anggota dan isi keterangan.')));
      return;
    }
    setState(() => _kirim = true);
    try {
      await beriPoin(userId: _userId!, poin: _poin, keterangan: _ketC.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$_poin poin diberikan.'),
        backgroundColor: AppColors.success,
      ));
      _ketC.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Gagal memberi poin.'),
        backgroundColor: AppColors.danger,
      ));
    }
    if (mounted) setState(() => _kirim = false);
  }

  @override
  Widget build(BuildContext context) {
    final anggota = ref.watch(daftarAnggotaProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Saka Point')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _userId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Anggota'),
                    items: anggota
                        .map((a) => DropdownMenuItem(
                            value: a['id'] as String,
                            child: Text('${a['nama']} (${a['krida']})')))
                        .toList(),
                    onChanged: (v) => setState(() => _userId = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Poin:', style: TextStyle(fontSize: 13.5)),
                      const Spacer(),
                      IconButton(
                        onPressed: () => setState(() => _poin -= 5),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$_poin',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16)),
                      IconButton(
                        onPressed: () => setState(() => _poin += 5),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  TextField(
                    controller: _ketC,
                    decoration: const InputDecoration(
                        labelText: 'Keterangan *',
                        hintText: 'mis. Kontribusi kepanitiaan Jambore'),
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
                : const Text('Beri Poin'),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Poin negatif (koreksi) dapat diberikan dengan menurunkan angka '
              'di bawah 0. Semua transaksi tercatat di audit log.',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
