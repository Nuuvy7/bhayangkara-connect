import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/structure_service.dart';
import '../../core/providers/structure_provider.dart';
import '../../core/widgets/section_header.dart';

/// Kelola struktur organisasi — hanya diakses Super Admin.
/// Keamanan tulis dijaga RLS di server (bukan sekadar UI).
class StructureEditScreen extends ConsumerWidget {
  const StructureEditScreen({super.key});

  Future<void> _formTambah(BuildContext context, WidgetRef ref) async {
    final bagianC = TextEditingController();
    final namaC = TextEditingController();
    final jabatanC = TextEditingController();
    String? bagianPilihan;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Tambah Pengurus'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: bagianPilihan,
                decoration: const InputDecoration(labelText: 'Bagian'),
                items: const ['Pamong', 'Ketua Saka', 'Dewan Saka', 'Pemimpin Krida']
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) => setDialog(() => bagianPilihan = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaC,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: jabatanC,
                decoration: const InputDecoration(
                    labelText: 'Jabatan', hintText: 'mis. Sekretaris / Krida LANTAS'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Simpan')),
          ],
        ),
      ),
    );

    if (ok != true || bagianPilihan == null) return;
    try {
      await StructureService.tambah(
        section: bagianPilihan!,
        name: namaC.text.trim(),
        position: jabatanC.text.trim(),
        orderIndex: DateTime.now().millisecondsSinceEpoch % 1000,
      );
      ref.invalidate(strukturProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Pengurus ditambahkan.'),
            backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString().contains('duplicate')
              ? 'Data serupa sudah ada.'
              : 'Gagal menambahkan — pastikan akunmu Super Admin.'),
          backgroundColor: AppColors.danger,
        ));
      }
    }
  }

  Future<void> _formUbah(BuildContext context, WidgetRef ref,
      Map<String, dynamic> item) async {
    final namaC = TextEditingController(text: item['name'] as String);
    final jabatanC = TextEditingController(text: item['position'] as String);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Pengurus'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: namaC,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: jabatanC,
              decoration: const InputDecoration(labelText: 'Jabatan'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await StructureService.ubah(
          id: item['id'] as String,
          name: namaC.text.trim(),
          position: jabatanC.text.trim());
      ref.invalidate(strukturProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Gagal mengubah.'),
            backgroundColor: AppColors.danger));
      }
    }
  }

  Future<void> _hapus(BuildContext context, WidgetRef ref, String id) async {
    try {
      await StructureService.hapus(id);
      ref.invalidate(strukturProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entri dihapus.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Gagal menghapus.'),
            backgroundColor: AppColors.danger));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final struktur = ref.watch(strukturProvider).value ?? [];
    final bagian = <String, List<Map<String, dynamic>>>{};
    for (final s in struktur) {
      bagian.putIfAbsent(s['section'] as String, () => []).add(s);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Struktur')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.gold,
        onPressed: () => _formTambah(context, ref),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 80),
        children: bagian.entries.expand((e) => [
          SectionHeader(title: e.key),
          ...e.value.map((o) => Card(
                child: ListTile(
                  leading: const Icon(Icons.drag_handle_outlined,
                      color: AppColors.textSecondary),
                  title: Text(o['name'] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 14)),
                  subtitle: Text(o['position'] as String,
                      style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _formUbah(context, ref, o),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            size: 20, color: AppColors.danger),
                        onPressed: () =>
                            _hapus(context, ref, o['id'] as String),
                      ),
                    ],
                  ),
                ),
              )),
        ]).toList(),
      ),
    );
  }
}
