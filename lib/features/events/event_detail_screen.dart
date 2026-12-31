import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_badge.dart';

/// Detail kegiatan: informasi lengkap + tombol pendaftaran (PRD 3.4).
class EventDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const EventDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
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
                  Row(
                    children: [
                      StatusBadge(
                        label: data['tipe'] as String,
                        color: AppColors.navy,
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(
                        label: data['status'] as String,
                        color: StatusBadge.warnaStatus(
                            (data['status'] as String).toLowerCase()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _InfoRow(
                      icon: Icons.calendar_month_outlined,
                      label: 'Tanggal',
                      nilai: null),
                  _InfoText(nilai: data['tanggal'] as String),
                  const SizedBox(height: 8),
                  const _InfoRow(
                      icon: Icons.schedule_outlined,
                      label: 'Waktu',
                      nilai: null),
                  _InfoText(nilai: data['jam'] as String),
                  const SizedBox(height: 8),
                  const _InfoRow(
                      icon: Icons.place_outlined,
                      label: 'Lokasi',
                      nilai: null),
                  _InfoText(nilai: data['lokasi'] as String),
                  const SizedBox(height: 8),
                  const _InfoRow(
                      icon: Icons.groups_outlined,
                      label: 'Peserta',
                      nilai: null),
                  _InfoText(nilai: '${data['peserta']} anggota terdaftar'),
                  const SizedBox(height: 8),
                  const _InfoRow(
                      icon: Icons.stars_outlined,
                      label: 'Saka Point',
                      nilai: null),
                  const _InfoText(nilai: '+10 poin untuk kehadiran'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text(
                        'Pendaftaran berhasil (mock) — integrasi backend menyusul.')),
              );
            },
            icon: const Icon(Icons.how_to_reg_outlined),
            label: const Text('Daftar Kegiatan'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {},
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
  final String? nilai;
  const _InfoRow({required this.icon, required this.label, this.nilai});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.navy),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _InfoText extends StatelessWidget {
  final String nilai;
  const _InfoText({required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 22),
      child: Text(nilai, style: const TextStyle(fontSize: 13)),
    );
  }
}
