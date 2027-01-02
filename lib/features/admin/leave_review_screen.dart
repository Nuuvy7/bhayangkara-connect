import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/status_badge.dart';

/// Antrean pengajuan izin + persetujuan via RPC (server-side).
class LeaveReviewScreen extends ConsumerWidget {
  const LeaveReviewScreen({super.key});

  Future<void> _review(
      BuildContext context, WidgetRef ref, String id, String keputusan) async {
    try {
      await reviewIzin(id, keputusan);
      ref.invalidate(izinMasukProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Pengajuan $keputusan.'),
          backgroundColor:
              keputusan == 'disetujui' ? AppColors.success : AppColors.warning,
        ));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Gagal memproses pengajuan.'),
          backgroundColor: AppColors.danger,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(izinMasukProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Pengajuan Izin')),
      body: list.isEmpty
          ? const Center(child: Text('Tidak ada pengajuan izin.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [for (final r in list) _kartuIzin(context, ref, r)],
            ),
    );
  }

  Widget _kartuIzin(BuildContext context, WidgetRef ref, Map<String, dynamic> r) {
    {
      final menunggu = r['status'] == 'menunggu';
      return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(r['nama'] as String,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 14)),
                            ),
                            StatusBadge(
                              label: r['status'] as String,
                              color: StatusBadge.warnaStatus(
                                  r['status'] as String),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${r['jenis']} • ${r['kegiatan']}',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600)),
                        const SizedBox(height: 6),
                        Text(r['alasan'] as String,
                            style: const TextStyle(fontSize: 12.5)),
                        if (menunggu) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.danger,
                                    side: BorderSide(
                                        color:
                                            AppColors.danger.withValues(alpha: 0.4)),
                                  ),
                                  onPressed: () =>
                                      _review(context, ref, r['id'] as String, 'ditolak'),
                                  icon: const Icon(Icons.close, size: 16),
                                  label: const Text('Tolak'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () => _review(
                                      context, ref, r['id'] as String, 'disetujui'),
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Setujui'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
  }
}
}