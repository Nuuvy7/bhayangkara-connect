import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/config/app_config.dart';
import '../../core/services/structure_service.dart';
import '../../core/services/data_repository.dart';
import '../../core/providers/structure_provider.dart';
import '../../core/widgets/section_header.dart';
import 'structure_edit_screen.dart';

/// Struktur organisasi — dibaca dari tabel organizational_structure.
/// Super Admin melihat tombol kelola (validasi tulis tetap di RLS server).
class OrganizationScreen extends ConsumerWidget {
  const OrganizationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final struktur = ref.watch(strukturProvider).value ?? [];
    final profil = ref.watch(profilSayaProvider).value;
    final superAdmin = profil?['role'] == 'super_admin';

    // Kelompokkan per section
    final bagian = <String, List<Map<String, dynamic>>>{};
    for (final s in struktur) {
      bagian.putIfAbsent(s['section'] as String, () => []).add(s);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struktur Organisasi'),
        actions: [
          if (superAdmin)
            IconButton(
              tooltip: 'Kelola struktur',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const StructureEditScreen()),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () async => ref.invalidate(strukturProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: bagian.entries.expand((e) => [
            SectionHeader(title: e.key),
            ...e.value.map((o) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.navySoft,
                      child: o['name'] == '—'
                          ? const Icon(Icons.person_add_alt_1_outlined,
                              color: AppColors.gold)
                          : Text((o['name'] as String)[0],
                              style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700)),
                    ),
                    title: Text(o['name'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(o['position'] as String,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ),
                )),
          ]).toList(),
        ),
      ),
    );
  }
}
