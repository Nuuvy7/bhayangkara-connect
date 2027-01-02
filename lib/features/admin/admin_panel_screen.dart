import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import 'member_verification_screen.dart';
import 'create_event_screen.dart';
import 'announcement_admin_screen.dart';
import 'leave_review_screen.dart';
import 'points_admin_screen.dart';
import 'module_admin_screen.dart';
import 'audit_log_screen.dart';
import '../attendance/qr_host_screen.dart';
import '../members/members_list_screen.dart';

/// Panel Admin — hanya tampil & terisi untuk pengurus
/// (super_admin / pamong / dewan_saka / pemimpin_krida).
/// Keamanan sebenarnya di sisi server: RLS + RPC menolak akses tanpa wewenang
/// meski UI berusaha membuka halaman ini.
class AdminPanelScreen extends ConsumerWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilAsync = ref.watch(profilSayaProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Panel Admin')),
      body: profilAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48, color: AppColors.danger),
              const SizedBox(height: 12),
              const Text('Tidak dapat memuat panel admin.'),
              Text('$e', style: const TextStyle(fontSize: 11)),
            ],
          ),
        ),
        data: (profil) {
          final pengurus = apakahPengurus(profil);
          if (!pengurus) {
            return const EmptyAkses();
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              // Identitas admin aktif
              Card(
                margin: const EdgeInsets.all(16),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.navySoft,
                    child: Icon(Icons.admin_panel_settings_outlined,
                        color: AppColors.gold),
                  ),
                  title: Text(profil?['nama'] ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                      'Peran: ${(profil?['role'] as String?)?.replaceAll('_', ' ') ?? '-'}',
                      style: const TextStyle(fontSize: 12)),
                ),
              ),

              // Verifikasi anggota
              const SectionHeader(title: 'Verifikasi & Anggota'),
              const _PendingCount(),
              _menu(context, Icons.people_outline, 'Database Anggota',
                  const MembersListScreen()),
              _menu(context, Icons.admin_panel_settings_outlined, 'Beri Saka Point',
                  const PointsAdminScreen()),

              const SectionHeader(title: 'Kegiatan & Presensi'),
              _menu(context, Icons.add_circle_outline, 'Buat Kegiatan Baru',
                  const CreateEventScreen()),
              _menu(context, Icons.edit_note_outlined, 'Pengajuan Izin',
                  const LeaveReviewScreen()),

              const SectionHeader(title: 'Komunikasi'),
              _menu(context, Icons.campaign_outlined, 'Pengumuman Baru',
                  const AnnouncementAdminScreen()),

              const SectionHeader(title: 'Konten & Arsip'),
              _menu(context, Icons.school_outlined, 'Modul Akademi Baru',
                  const ModuleAdminScreen()),

              const SectionHeader(title: 'Tata Kelola'),
              _menu(context, Icons.receipt_long_outlined, 'Audit Log',
                  const AuditLogScreen()),
            ],
          );
        },
      ),
    );
  }

  Widget _menu(BuildContext context, IconData icon, String label, Widget halaman) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: ListTile(
        leading: Icon(icon, color: AppColors.navy),
        title: Text(label, style: const TextStyle(fontSize: 14)),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => halaman)),
      ),
    );
  }
}


class _PendingCount extends ConsumerWidget {
  const _PendingCount();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(anggotaPendingProvider);
    return pending.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text('Gagal memuat: $e',
            style: const TextStyle(fontSize: 12, color: AppColors.danger)),
      ),
      data: (list) => Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Badge(
              label: Text('${list.length}'),
              isLabelVisible: list.isNotEmpty,
              child: const Icon(Icons.how_to_reg_outlined, color: AppColors.warning),
            ),
          ),
          title: const Text('Anggota Menunggu Verifikasi',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text(
              list.isEmpty
                  ? 'Tidak ada antrean — semua anggota sudah diverifikasi.'
                  : 'Ketuk untuk memverifikasi pendaftar baru.',
              style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right, size: 20),
          onTap: list.isEmpty
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const MemberVerificationScreen()),
                ),
        ),
      ),
    );
  }
}

/// Tampilan ketika akun bukan pengurus mencoba membuka panel admin.
class EmptyAkses extends StatelessWidget {
  const EmptyAkses({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 56, color: AppColors.danger),
            const SizedBox(height: 12),
            const Text('Akses Terbatas',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 6),
            const Text(
              'Panel Admin hanya untuk Super Admin, Pamong, '
              'Dewan Saka, dan Pemimpin Krida.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
