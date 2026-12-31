import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/status_badge.dart';
import 'event_detail_screen.dart';

/// Kalender & daftar kegiatan (PRD 3.4).
/// Tanggal ditampilkan lengkap dengan bulan & tahun agar tidak ambigu.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _filter = 'Semua';

  static const _filters = [
    'Semua', 'Latihan Rutin', 'Acara Khusus', 'Rapat', 'Sosialisasi',
  ];

  @override
  Widget build(BuildContext context) {
    final semua = MockData.kegiatan
        .where((e) => _filter == 'Semua' || e['tipe'] == _filter)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Kegiatan & Jadwal')),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: _filters.map((f) {
                final aktif = f == _filter;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: aktif,
                    onSelected: (_) => setState(() => _filter = f),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: aktif ? AppColors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: semua.length,
              itemBuilder: (context, i) {
                final e = semua[i];
                final dt = e['tanggal_dt'] as DateTime;
                final sisa = (e['max'] as int) - (e['peserta'] as int);
                final terdaftar = e['terdaftarSaya'] == true;
                final pengurus = e['pengurus'] == true;
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => EventDetailScreen(data: e)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Kotak tanggal: hari, angka, bulan & tahun
                          Container(
                            width: 56,
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  Formatters.hari(dt),
                                  style: const TextStyle(
                                      color: AppColors.white, fontSize: 9),
                                ),
                                Text(
                                  '${dt.day}',
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${Formatters.bulan(dt).substring(0, 3)} ${dt.year}',
                                  style: const TextStyle(
                                      color: AppColors.white, fontSize: 8.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        e['judul'] as String,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ),
                                    // Status keikutsertaan akun demo
                                    StatusBadge(
                                      label: terdaftar ? 'Terdaftar' : (e['status'] as String),
                                      color: terdaftar
                                          ? AppColors.success
                                          : StatusBadge.warnaStatus(
                                              (e['status'] as String)
                                                  .toLowerCase()),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${e['tipe']} • ${e['jam']}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600)),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.place_outlined,
                                        size: 13,
                                        color: Colors.grey.shade600),
                                    const SizedBox(width: 3),
                                    Expanded(
                                      child: Text(e['lokasi'] as String,
                                          style: const TextStyle(
                                              fontSize: 12)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    // Pembeda kegiatan pengurus / umum
                                    if (pengurus)
                                      const StatusBadge(
                                          label: 'Khusus Pengurus',
                                          color: AppColors.warning)
                                    else
                                      const StatusBadge(
                                          label: 'Umum',
                                          color: AppColors.navy),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${e['peserta']}/${e['max']} peserta',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.goldText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '+${e['poin']} poin',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.goldText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (e['catatan'] != null) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.warning
                                          .withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      e['catatan'] as String,
                                      style: const TextStyle(
                                          fontSize: 10.5, height: 1.35),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                // Petunjuk kartu bisa diketuk untuk detail
                                Row(
                                  children: [
                                    Text(
                                      terdaftar
                                          ? 'Ketuk untuk detail & pengajuan izin'
                                          : (sisa > 0
                                              ? 'Ketuk untuk daftar ($sisa kuota tersisa)'
                                              : 'Kuota penuh'),
                                      style: TextStyle(
                                          fontSize: 10.5,
                                          color: Colors.grey.shade500),
                                    ),
                                    const Spacer(),
                                    Icon(Icons.chevron_right,
                                        size: 16, color: Colors.grey.shade500),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
