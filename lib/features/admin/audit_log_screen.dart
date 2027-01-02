import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';

/// Jejak audit — khusus Super Admin & Pamong (RLS membatasi).
class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(auditLogProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Audit Log')),
      body: list.isEmpty
          ? const Center(child: Text('Tidak ada catatan / akses ditolak.'))
          : RefreshIndicator(
              color: AppColors.navy,
              onRefresh: () async => ref.invalidate(auditLogProvider),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: list.map((r) {
                  final warna = switch (r['aksi']) {
                    'INSERT' => AppColors.success,
                    'UPDATE' => AppColors.warning,
                    'DELETE' => AppColors.danger,
                    _ => AppColors.textSecondary,
                  };
                  return Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: warna.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          (r['aksi'] as String).substring(0, 1),
                          style: TextStyle(
                              color: warna, fontWeight: FontWeight.w800),
                        ),
                      ),
                      title: Text('${r['aksi']} ${r['tabel']}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${r['oleh']} • ${r['waktu']}\nrecord: ${r['record']}',
                          style: const TextStyle(fontSize: 11, height: 1.3)),
                      isThreeLine: true,
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }
}
