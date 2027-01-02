import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/status_badge.dart';

/// Rekapitulasi kehadiran pribadi — data live.
class AttendanceRecapScreen extends ConsumerWidget {
  const AttendanceRecapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final riwayat = ref.watch(rekapKehadiranProvider).value ?? [];
    final hadir = riwayat.where((r) => r['status'] == 'hadir').length;
    final izin = riwayat.where((r) => r['status'] == 'izin').length;
    final sakit = riwayat.where((r) => r['status'] == 'sakit').length;
    final alpha = riwayat.where((r) => r['status'] == 'alpha').length;

    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Kehadiran')),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () async => ref.invalidate(rekapKehadiranProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _ringkas('$hadir', 'Hadir', AppColors.success),
                    _ringkas('$izin', 'Izin', AppColors.warning),
                    _ringkas('$sakit', 'Sakit', AppColors.navy),
                    _ringkas('$alpha', 'Alpa', AppColors.danger),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (riwayat.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                    child: Text('Belum ada riwayat kehadiran.',
                        style: TextStyle(fontSize: 12.5))),
              )
            else
              ...riwayat.map((r) => Card(
                    child: ListTile(
                      title: Text(r['kegiatan'] as String,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Text(r['tanggal'] as String,
                          style: const TextStyle(fontSize: 12)),
                      trailing: StatusBadge(
                        label: (r['status'] as String).toUpperCase(),
                        color: StatusBadge.warnaStatus(r['status'] as String),
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _ringkas(String angka, String label, Color color) {
    return Column(
      children: [
        Text(angka,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
