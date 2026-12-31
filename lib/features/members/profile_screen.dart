import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/status_badge.dart';
import '../auth/auth_controller.dart';
import '../attendance/attendance_recap_screen.dart';
import '../points/points_screen.dart';
import '../archive/archive_screen.dart';
import '../members/members_list_screen.dart';
import 'digital_card_screen.dart';

/// Tab Profil: data diri, menu administratif sesuai peran, dan keluar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = MockData.profil;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.navy,
                    child:
                        Icon(Icons.person, color: AppColors.gold, size: 36),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p['nama'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        Text(p['nomor'] as String,
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(height: 6),
                        StatusBadge(
                            label: p['status'] as String,
                            color: AppColors.success),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _menu(context, Icons.badge_outlined, 'Kartu Anggota Digital',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalCardScreen()))),
          _menu(context, Icons.fact_check_outlined, 'Rekap Kehadiran',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceRecapScreen()))),
          _menu(context, Icons.stars_outlined, 'Saka Point & Penghargaan',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PointsScreen()))),
          _menu(context, Icons.folder_outlined, 'Dokumentasi & E-Arsip',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArchiveScreen()))),
          _menu(context, Icons.people_outline, 'Database Anggota (Pengurus)',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersListScreen()))),
          _menu(context, Icons.lock_outline, 'Ubah Kata Sandi', () {}),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
          const SizedBox(height: 8),
          Text(
            'Bhayangkara Connect v0.1.0 (Fase 1 UI)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, IconData icon, String label,
      VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: AppColors.navy),
        title: Text(label, style: const TextStyle(fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}
