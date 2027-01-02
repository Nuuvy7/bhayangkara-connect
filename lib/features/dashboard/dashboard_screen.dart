import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/status_badge.dart';
import '../attendance/attendance_recap_screen.dart';
import '../archive/archive_screen.dart';
import '../members/members_list_screen.dart';
import '../members/digital_card_screen.dart';
import '../aspirations/aspirations_screen.dart';
import '../events/events_screen.dart';
import '../points/points_screen.dart';
import '../members/friends_screen.dart';
import '../members/organization_screen.dart';

/// Beranda: sapaan personal, pengumuman, kegiatan terdekat,
/// dan akses cepat ke fitur utama (PRD 3.1).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profil = MockData.profil;
    final kegiatanTerdekat = MockData.kegiatan.first;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // --- Header Navy ---
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            decoration: const BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const AppLogo(size: 44),
                    const SizedBox(width: 12),
                    // Satu baris — hanya menyusut jika layar sangat sempit
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Bhayangkara Connect',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            letterSpacing: 0.3,
                          ),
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
                    // Avatar: navy dengan ikon emas (konsisten dengan Profil)
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.navySoft,
                      child: Icon(Icons.person, color: AppColors.gold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang,',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 15),
                          ),
                          // Nama sangat menonjol: elemen identitas utama header
                          Text(
                            profil['nama'] as String,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 24,
                              height: 1.15,
                              letterSpacing: 0.2,
                            ),
                          ),
                          Text(
                            '${profil['krida']} • ${profil['pangkalan']}',
                            style: const TextStyle(
                                color: AppColors.gold, fontSize: 14,
                                fontWeight: FontWeight.w700, height: 1.25),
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

          // --- Akses Cepat: fungsi yang TIDAK ada di navigasi bawah ---
          SectionHeader(title: 'Akses Cepat'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    _quickAccess(context, Icons.fact_check_outlined, 'Rekap Hadir',
                        AppColors.navy, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceRecapScreen()))),
                    _quickAccess(context, Icons.badge_outlined, 'Kartu Anggota',
                        AppColors.goldText, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalCardScreen()))),
                    _quickAccess(context, Icons.folder_outlined, 'E-Arsip',
                        AppColors.navy, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArchiveScreen()))),
                    _quickAccess(context, Icons.campaign_outlined, 'Aspirasi',
                        AppColors.goldText, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AspirationsScreen()))),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _quickAccess(context, Icons.group_add_outlined, 'Teman',
                        AppColors.goldText, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendsScreen()))),
                    _quickAccess(context, Icons.account_tree_outlined, 'Struktur',
                        AppColors.navy, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrganizationScreen()))),
                    _quickAccess(context, Icons.stars_outlined, 'Saka Point',
                        AppColors.goldText, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PointsScreen()))),
                    _quickAccess(context, Icons.people_outline, 'Anggota',
                        AppColors.navy, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersListScreen()))),
                  ],
                ),
              ],
            ),
          ),

          // --- Statistik Keaktifan Anggota ---
          SectionHeader(title: 'Statistik Keaktifan'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statik('92%', 'Kehadiran', AppColors.success),
                    _pembatas(),
                    _statik('340', 'Poin', AppColors.goldText),
                    _pembatas(),
                    _statik('2', 'Badge', AppColors.navy),
                    _pembatas(),
                    _statik('4x', 'Streak', AppColors.warning),
                  ],
                ),
              ),
            ),
          ),

          // --- Pengumuman ---
          SectionHeader(title: 'Pengumuman', actionLabel: 'Lihat Semua'),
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
            onAction: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const EventsScreen())),
          ),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              title: Text(
                kegiatanTerdekat['judul'] as String,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${kegiatanTerdekat['tanggal']} • ${kegiatanTerdekat['jam']}\n'
                  '${kegiatanTerdekat['lokasi']} • +${kegiatanTerdekat['poin']} poin',
                  style: const TextStyle(fontSize: 12, height: 1.4),
                ),
              ),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const EventsScreen())),
            ),
          ),

          // --- Saka Point ringkas (satu kartu, satu aksi) ---
          SectionHeader(title: 'Saka Point'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.stars, color: AppColors.goldText),
              ),
              title: Text(
                '${profil['poin']} poin',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.textPrimary),
              ),
              subtitle: const Text('2 badge tercapai • Peringkat 5 dari 46',
                  style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
              // Satu titik aksi: ketuk kartu -> riwayat poin lengkap
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => const PointsScreen())),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statik(String angka, String label, Color warna) {
    return Column(
      children: [
        Text(angka,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: warna)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                fontSize: 10.5, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _pembatas() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.grey.shade300,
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
}
