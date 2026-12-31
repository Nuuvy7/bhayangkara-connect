import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_badge.dart';

/// Rekapitulasi kehadiran pribadi. Pengurus mendapat tampilan rekap
/// seluruh anggota + ekspor PDF/Excel (Fase 3).
class AttendanceRecapScreen extends StatelessWidget {
  const AttendanceRecapScreen({super.key});

  // Mock rekap 6 kegiatan terakhir.
  static final _riwayat = [
    {'kegiatan': 'Latihan Rutin #11', 'tanggal': '10 Mei 2026', 'status': 'hadir'},
    {'kegiatan': 'Pelatihan P3K', 'tanggal': '1 Mei 2026', 'status': 'hadir'},
    {'kegiatan': 'Rapat Koordinasi', 'tanggal': '25 Apr 2026', 'status': 'izin'},
    {'kegiatan': 'Latihan Rutin #10', 'tanggal': '19 Apr 2026', 'status': 'hadir'},
    {'kegiatan': 'Bakti Sosial', 'tanggal': '12 Apr 2026', 'status': 'sakit'},
    {'kegiatan': 'Latihan Rutin #9', 'tanggal': '5 Apr 2026', 'status': 'alpha'},
  ];

  @override
  Widget build(BuildContext context) {
    final hadir = _riwayat.where((r) => r['status'] == 'hadir').length;
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Kehadiran')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Ringkasan
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ringkas('$hadir', 'Hadir', AppColors.success),
                  _ringkas('1', 'Izin', AppColors.warning),
                  _ringkas('1', 'Sakit', AppColors.navy),
                  _ringkas('1', 'Alpa', AppColors.danger),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._riwayat.map((r) => Card(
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
    );
  }

  Widget _ringkas(String angka, String label, Color color) {
    return Column(
      children: [
        Text(angka,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
