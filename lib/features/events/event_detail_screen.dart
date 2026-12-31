import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_badge.dart';
import '../attendance/leave_request_screen.dart';

/// Detail kegiatan: informasi lengkap, kuota, status keikutsertaan,
/// catatan dispensasi, dan tombol pendaftaran (PRD 3.4).
class EventDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const EventDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final terdaftar = data['terdaftarSaya'] == true;
    final pengurus = data['pengurus'] == true;
    final sisa = (data['max'] as int) - (data['peserta'] as int);

    return Scaffold(
      appBar: AppBar(title: Text(data['judul'] as String)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusBadge(
                          label: data['tipe'] as String, color: AppColors.navy),
                      StatusBadge(
                          label: pengurus ? 'Khusus Pengurus' : 'Umum',
                          color: pengurus ? AppColors.warning : AppColors.navySoft),
                      StatusBadge(
                        label: terdaftar
                            ? 'Kamu Terdaftar'
                            : (data['status'] as String),
                        color: terdaftar
                            ? AppColors.success
                            : StatusBadge.warnaStatus(
                                (data['status'] as String).toLowerCase()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Tanggal',
                      nilai: data['tanggal'] as String),
                  _InfoRow(
                      icon: Icons.schedule_outlined,
                      label: 'Waktu',
                      nilai: data['jam'] as String),
                  _InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Lokasi',
                      nilai: data['lokasi'] as String),
                  _InfoRow(
                      icon: Icons.groups_outlined,
                      label: 'Peserta',
                      nilai:
                          '${data['peserta']} dari ${data['max']} kuota (sisa $sisa)'),
                  _InfoRow(
                      icon: Icons.stars_outlined,
                      label: 'Saka Point',
                      nilai: '+${data['poin']} poin untuk kehadiran'),
                ],
              ),
            ),
          ),

          // Catatan dispensasi / izin (kegiatan jam sekolah / malam)
          if (data['catatan'] != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      size: 18, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      data['catatan'] as String,
                      style: const TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),
          // Aksi utama menyesuaikan status keikutsertaan
          FilledButton.icon(
            onPressed: terdaftar
                ? null
                : () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                          'Pendaftaran "${data['judul']}" berhasil (contoh) — '
                          'integrasi backend menyusul.'),
                      backgroundColor: AppColors.success,
                    ));
                  },
            icon: Icon(terdaftar
                ? Icons.check_circle_outline
                : Icons.how_to_reg_outlined),
            label: Text(terdaftar
                ? 'Kamu Sudah Terdaftar'
                : (sisa > 0 ? 'Daftar Kegiatan' : 'Kuota Penuh')),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      LeaveRequestScreen(eventTitle: data['judul'] as String)),
            ),
            icon: const Icon(Icons.edit_note_outlined),
            label: const Text('Ajukan Izin Tidak Hadir'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String nilai;
  const _InfoRow({required this.icon, required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.navy),
          const SizedBox(width: 8),
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(nilai,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
