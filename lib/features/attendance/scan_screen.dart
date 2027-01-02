import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'attendance_recap_screen.dart';
import 'scan_live_screen.dart';
import '../../core/config/app_config.dart';

/// Halaman Scan QR Presensi (tab utama ke-3).
/// Sementara UI mock — kamera & mobile_scanner diintegrasikan saat backend.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Presensi')),
      // TODO(backend): pindai QR dinamis via mobile_scanner -> rpc_check_in_with_qr.
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.navy, width: 2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.qr_code_scanner,
                        size: 90,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Arahkan kamera ke QR Code\nyang ditampilkan panitia',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'QR hanya berlaku beberapa menit (dinamis & anti-foto).',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11.5, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              // Kalau server aktif: buka kamera scanner asli.
              onPressed: AppConfig.isSupabaseConfigured
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ScanLiveScreen()))
                  : () {
                // Konfirmasi hasil scan harus selalu terlihat jelas
                // agar anggota yakin absensinya tercatat.
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content:
                      Text('Presensi BERHASIL tercatat — Latihan Rutin #12. +10 poin.'),
                  backgroundColor: AppColors.success,
                  duration: Duration(seconds: 3),
                ));
              },
              icon: Icon(AppConfig.isSupabaseConfigured
                  ? Icons.qr_code_scanner
                  : Icons.check_circle_outline),
              label: Text(AppConfig.isSupabaseConfigured
                  ? 'Buka Kamera Scanner'
                  : 'Simulasi Scan Berhasil'),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const AttendanceRecapScreen()),
              ),
              child: const Text('Lihat Rekap Kehadiran Saya'),
            ),
          ],
        ),
      ),
    );
  }
}
