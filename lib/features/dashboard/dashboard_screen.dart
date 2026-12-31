import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/status_badge.dart';
import '../members/digital_card_screen.dart';
import '../aspirations/aspirations_screen.dart';
import '../events/events_screen.dart';
import '../points/points_screen.dart';

/// Beranda: sapaan personal, pengumuman, kegiatan terdekat,
/// dan akses cepat ke fitur utama (PRD 3.1).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profil = MockData.profil;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // --- Header Navy ---
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Bhayangkara\nConnect',
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Stack(
                      children: [
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(Icons.notifications_outlined,
                              color: AppColors.white),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 16,
                            height: 16,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                            child: const Text(
                              '3',
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navyDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.gold,
                      child: Icon(Icons.person, color: AppColors.navyDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang,',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12),
                          ),
                          Text(
                            profil['nama'] as String,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${profil['krida']} • ${profil['pangkalan']}',
                            style: const TextStyle(
                                color: AppColors.gold, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                        label: profil['status'] as String,
                        color: AppColors.gold),
                  ],
                ),
              ],
            ),
          ),

          // --- Akses Cepat ---
          SectionHeader(title: 'Akses Cepat'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _quickAccess(context, Icons.qr_code_scanner, 'Scan QR', AppColors.navy,
                    () => _pindahTab(context, 2)),
                _quickAccess(context, Icons.badge_outlined, 'Kartu Anggota', AppColors.goldSoft,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalCardScreen()))),
                _quickAccess(context, Icons.school_outlined, 'Akademi', AppColors.navy,
                    () => _pindahTab(context, 3)),
                _quickAccess(context, Icons.campaign_outlined, 'Aspirasi', AppColors.goldSoft,
                    () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AspirationsScreen()))),
              ],
            ),
          ),

          // --- Pengumuman ---
          SectionHeader(
            title: 'Pengumuman',
            actionLabel: 'Lihat Semua',
            onAction: () {},
          ),
          ...MockData.pengumuman.map((p) => Card(
                child: ListTile(
                  title: Text(
                    p['judul'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      p['isi'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  trailing: Text(
                    p['tanggal'] as String,
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                  ),
                ),
              )),

          // --- Kegiatan Terdekat ---
          SectionHeader(
            title: 'Kegiatan Terdekat',
            actionLabel: 'Lihat Semua',
            onAction: () => _pindahTab(context, 1),
          ),
          Builder(builder: (context) {
            final e = MockData.kegiatan.first;
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.event,
                              color: AppColors.gold, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            e['judul'] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('${e['tanggal']} • ${e['jam']}',
                        style: const TextStyle(fontSize: 12.5)),
                    Text('Lokasi: ${e['lokasi']}',
                        style: const TextStyle(fontSize: 12.5)),
                    const SizedBox(height: 4),
                    Text(
                      'Saka Point: +10 • ${e['peserta']} peserta terdaftar',
                      style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.goldSoft,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }),

          // --- Saka Point ringkas ---
          SectionHeader(
            title: 'Saka Point',
            actionLabel: 'Riwayat',
            onAction: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PointsScreen())),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.stars, color: AppColors.goldSoft),
              ),
              title: Text(
                '${profil['poin']} Poin',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.textPrimary),
              ),
              subtitle: const Text('2 badge tercapai • Peringkat 5 dari 46',
                  style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PointsScreen())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAccess(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  /// Buka daftar kegiatan lengkap dari dashboard.
  void _pindahTab(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EventsScreen()),
    );
  }
}
