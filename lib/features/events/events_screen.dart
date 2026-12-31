import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/status_badge.dart';
import 'event_detail_screen.dart';

/// Kalender & daftar kegiatan (PRD 3.4).
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _filter = 'Semua';

  static const _filters = ['Semua', 'Latihan Rutin', 'Kegiatan', 'Rapat', 'Sosialisasi'];

  @override
  Widget build(BuildContext context) {
    final semua = MockData.kegiatan
        .where((e) => _filter == 'Semua' || e['tipe'] == _filter)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Kegiatan & Jadwal')),
      body: Column(
        children: [
          // Filter kategori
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
                          // Kotak tanggal
                          Container(
                            width: 52,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  '${(e['tanggal_dt'] as DateTime).day}',
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  Formatters.hari(e['tanggal_dt'] as DateTime),
                                  style: const TextStyle(
                                      color: AppColors.white, fontSize: 9),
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
                                    StatusBadge(
                                      label: e['status'] as String,
                                      color: StatusBadge.warnaStatus(
                                          (e['status'] as String).toLowerCase()),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text('${e['tipe']} • ${e['jam']}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600)),
                                Text('📍 ${e['lokasi']}',
                                    style: const TextStyle(fontSize: 12)),
                                const SizedBox(height: 4),
                                Text(
                                  '${e['peserta']} peserta terdaftar',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.goldSoft,
                                    fontWeight: FontWeight.w600,
                                  ),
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
