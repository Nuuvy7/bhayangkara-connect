import 'dart:async';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/event_service.dart';

/// Layar panitia: menampilkan QR presensi dinamis untuk sebuah kegiatan.
/// QR diperbarui otomatis setiap TTL berakhir (anti-screenshot, sesuai BRD).
/// Token hanya disimpan hash di server — screenshot teman tidak berguna.
class QrHostScreen extends StatefulWidget {
  final String eventId;
  final String judul;
  const QrHostScreen({super.key, required this.eventId, required this.judul});

  @override
  State<QrHostScreen> createState() => _QrHostScreenState();
}

class _QrHostScreenState extends State<QrHostScreen> {
  String? _token;
  DateTime? _kedaluwarsa;
  Timer? _timer;
  bool _memuat = false;
  String? _error;

  Future<void> _terbitkanQR() async {
    setState(() { _memuat = true; _error = null; });
    try {
      final token = await EventService.bukaSesiQR(widget.eventId, ttlMenit: 5);
      setState(() {
        _token = token;
        _kedaluwarsa = DateTime.now().add(const Duration(minutes: 5));
      });
      _mulaiHitung();
    } catch (e) {
      setState(() => _error =
          'Gagal menerbitkan QR — pastikan akunmu berwenang untuk kegiatan ini.');
    }
    if (mounted) setState(() => _memuat = false);
  }

  void _mulaiHitung() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_kedaluwarsa != null && DateTime.now().isAfter(_kedaluwarsa!)) {
        t.cancel();
        _terbitkanQR(); // auto-refresh QR saat kedaluwarsa
      } else if (mounted) {
        setState(() {}); // update sisa detik
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _terbitkanQR();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sisa = _kedaluwarsa?.difference(DateTime.now()).inSeconds ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text('QR Presensi — ${widget.judul}')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Kotak QR — qr_flutter: QR asli dari token mentah
              Container(
                width: 260,
                height: 260,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: _token != null && sisa > 60
                          ? AppColors.success
                          : AppColors.warning,
                      width: 3),
                ),
                child: _memuat
                    ? const Center(child: CircularProgressIndicator())
                    : _token == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline, size: 48,
                                  color: AppColors.danger),
                              const SizedBox(height: 12),
                              Text(_error ?? '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // QR asli: payload <event_id>|<token> — dipindai scanner anggota
                              QrImageView(
                                data: '${widget.eventId}|$_token',
                                size: 170,
                                backgroundColor: AppColors.white,
                                errorCorrectionLevel: QrErrorCorrectLevel.H,
                              ),
                              const SizedBox(height: 8),
                              Text('Sisa berlaku: ${sisa}s',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                      color: sisa > 60
                                          ? AppColors.success
                                          : AppColors.warning)),
                            ],
                          ),
              ),
              const SizedBox(height: 16),
              const Text(
                'QR diperbarui otomatis setiap 5 menit.\n'
                'Screenshot QR lama tidak akan berfungsi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _memuat ? null : _terbitkanQR,
                icon: const Icon(Icons.refresh),
                label: const Text('Terbitkan QR Baru'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
