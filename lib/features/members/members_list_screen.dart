import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/status_badge.dart';

/// Database anggota — data live dari Supabase (RLS: pengurus melihat semua).
class MembersListScreen extends ConsumerStatefulWidget {
  const MembersListScreen({super.key});

  @override
  ConsumerState<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends ConsumerState<MembersListScreen> {
  String _query = '';
  String? _krida;

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(daftarAnggotaProvider).value ?? [];
    final hasil = semua.where((a) {
      final cocokQuery = _query.isEmpty ||
          (a['nama'] as String).toLowerCase().contains(_query.toLowerCase()) ||
          (a['nomor'] as String).toLowerCase().contains(_query.toLowerCase());
      final cocokKrida = _krida == null || a['krida'] == _krida;
      return cocokQuery && cocokKrida;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Database Anggota')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau nomor anggota...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [null, 'LANTAS', 'TIBMAS', 'P2B', 'TPTKP'].map((k) {
                final aktif = _krida == k;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(k ?? 'Semua Krida'),
                    selected: aktif,
                    onSelected: (_) => setState(() => _krida = k),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: aktif ? AppColors.white : AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: hasil.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: hasil.length,
                    itemBuilder: (context, i) {
                      final a = hasil[i];
                      final status = a['status'] as String;
                      final pending = status == 'pending_verification';
                      final roleLabel = switch (a['role']) {
                        'super_admin' => 'Super Admin',
                        'pamong' => 'Pamong',
                        'dewan_saka' => 'Dewan Saka',
                        'pemimpin_krida' => 'Pimpin Krida',
                        _ => 'Anggota',
                      };
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: pending
                                ? AppColors.warning.withValues(alpha: 0.15)
                                : AppColors.navy.withValues(alpha: 0.1),
                            child: Text(
                              (a['nama'] as String)[0],
                              style: TextStyle(
                                color: pending ? AppColors.warning : AppColors.navy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          title: Text(a['nama'] as String,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text(
                              '${a['nomor']} • ${a['krida']}\n$roleLabel',
                              style: const TextStyle(fontSize: 12, height: 1.35)),
                          isThreeLine: true,
                          trailing: StatusBadge(
                            label: pending ? 'Pending' : 'Aktif',
                            color: pending ? AppColors.warning : AppColors.success,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
