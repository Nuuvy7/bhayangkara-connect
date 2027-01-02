import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';

/// Direktori anggota aktif — data live dari Supabase.
/// (Fitur pertemanan penuh: butuh tabel relasi — masuk batch backend lanjutan.)
class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(temanProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Teman Sesama Anggota')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SectionHeader(title: 'Anggota Aktif'),
          ...list.map((t) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.navySoft,
                    child: Text(
                      (t['nama'] as String)[0],
                      style: const TextStyle(
                          color: AppColors.gold, fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(t['nama'] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('Krida ${t['krida']}',
                      style: const TextStyle(fontSize: 12)),
                ),
              )),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Daftar anggota terverifikasi. Fitur permintaan pertemanan '
              'menyusul setelah tabel relasi pertemanan disiapkan.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
