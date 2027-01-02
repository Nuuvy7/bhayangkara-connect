import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/event_service.dart';

/// Scanner QR presensi anggota — kamera asli via mobile_scanner.
/// Payload QR: <event_id>|<token> lalu diproses via rpc_check_in_with_qr.
class ScanLiveScreen extends StatefulWidget {
  const ScanLiveScreen({super.key});

  @override
  State<ScanLiveScreen> createState() => _ScanLiveScreenState();
}

class _ScanLiveScreenState extends State<ScanLiveScreen> {
  final MobileScannerController _kamera = MobileScannerController();
  bool _memproses = false;

  Future<void> _onScan(BarcodeCapture capture) async {
    if (_memproses || capture.barcodes.isEmpty) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null || !raw.contains('|')) return;
    _memproses = true;
    final parts = raw.split('|');
    try {
      final hasil = await EventService.checkIn(parts[0], parts[1]);
      if (!mounted) return;
      final poin = hasil['points_awarded'] ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Presensi BERHASIL tercatat!${poin > 0 ? ' +$poin poin' : ''}'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 3),
      ));
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      String pesan = 'Gagal presensi. Coba lagi.';
      final s = e.toString();
      if (s.contains('sudah tercatat')) pesan = 'Kehadiranmu sudah tercatat sebelumnya.';
      else if (s.contains('kedaluwarsa')) pesan = 'QR sudah kedaluwarsa — minta panitia QR baru.';
      else if (s.contains('jendela waktu')) pesan = 'Presensi belum dibuka / sudah ditutup.';
      else if (s.contains('anggota aktif')) pesan = 'Akunmu belum diverifikasi pengurus.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(pesan), backgroundColor: AppColors.danger));
      await Future.delayed(const Duration(seconds: 2));
      _memproses = false; // izinkan scan ulang
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _kamera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Presensi')),
      body: Stack(
        children: [
          MobileScanner(
            controller: _kamera,
            onDetect: _onScan,
          ),
          // Overlay panduan
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyDark.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Arahkan kamera ke QR yang ditampilkan panitia.\n'
                'Presensi hanya berlaku dalam jendela waktu kegiatan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.white, fontSize: 12.5, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
