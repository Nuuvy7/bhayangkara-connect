import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/section_header.dart';
import '../auth/auth_controller.dart';
import '../admin/admin_panel_screen.dart';
import '../attendance/attendance_recap_screen.dart';
import '../points/points_screen.dart';
import '../archive/archive_screen.dart';
import '../members/members_list_screen.dart';
import '../aspirations/aspirations_screen.dart';
import 'digital_card_screen.dart';
import 'friends_screen.dart';
import 'organization_screen.dart';

/// Tab Profil: data diri live dari Supabase, menu terkelompokkan, keluar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(profilSayaProvider).value ?? MockData.profil;
    final pengurus = apakahPengurus(profil);

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.navySoft,
                        child: Icon(Icons.person,
                            color: AppColors.gold, size: 36),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profil['nama'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(profil['nomor'] as String,
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 6),
                            StatusBadge(
                                label: profil['status'] as String,
                                color: (profil['status'] as String) == 'Aktif'
                                    ? AppColors.success
                                    : AppColors.warning),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _infoRow(Icons.groups_outlined, 'Krida', profil['krida'] as String),
                  _infoRow(Icons.school_outlined, 'Pangkalan', profil['pangkalan'] as String),
                  _infoRow(Icons.workspace_premium_outlined, 'Peran',
                      (profil['role'] as String?)?.replaceAll('_', ' ') ?? 'Anggota'),
                  TextButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Edit profil tersedia di batch berikutnya.')),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Profil & Foto'),
                  ),
                ],
              ),
            ),
          ),

          const SectionHeader(title: 'Akun Anggota'),
          _menu(context, Icons.badge_outlined, 'Kartu Anggota Digital',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DigitalCardScreen()))),
          _menu(context, Icons.fact_check_outlined, 'Rekap Kehadiran',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceRecapScreen()))),
          _menu(context, Icons.stars_outlined, 'Saka Point',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PointsScreen()))),
          _menu(context, Icons.campaign_outlined, 'Aspirasi Saya',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AspirationsScreen()))),
          _menu(context, Icons.group_add_outlined, 'Teman Sesama Anggota',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendsScreen()))),
          _menu(context, Icons.account_tree_outlined, 'Struktur Organisasi',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrganizationScreen()))),

          // Menu administratif hanya untuk pengurus (validasi server via RLS).
          if (pengurus) ...[
            const SectionHeader(title: 'Panel Pengurus'),
            _menu(context, Icons.admin_panel_settings_outlined, 'Panel Admin',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPanelScreen()))),
            _menu(context, Icons.people_outline, 'Database Anggota',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MembersListScreen()))),
          ],

          const SectionHeader(title: 'Pengaturan'),
          _menu(context, Icons.folder_outlined, 'Dokumentasi & E-Arsip',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArchiveScreen()))),
          _menu(context, Icons.notifications_outlined, 'Pengaturan Notifikasi', () {}),
          _menu(context, Icons.lock_outline, 'Ubah Kata Sandi', () {}),
          _menu(context, Icons.help_outline, 'Bantuan & Kontak Pembina', () {}),

          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: BorderSide(color: AppColors.danger.withValues(alpha: 0.4)),
            ),
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
          const SizedBox(height: 8),
          Text(
            AppConfig.isSupabaseConfigured
                ? 'Bhayangkara Connect — tersambung server'
                : 'Bhayangkara Connect — mode uji (tanpa server)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.navy),
          const SizedBox(width: 8),
          SizedBox(
            width: 88,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(nilai,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, IconData icon, String label,
      VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        leading: Icon(icon, color: AppColors.navy),
        title: Text(label, style: const TextStyle(fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
      ),
    );
  }
}
