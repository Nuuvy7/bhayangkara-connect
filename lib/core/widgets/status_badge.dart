import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Label status berbentuk pil berwarna (status keanggotaan, izin, aspirasi).
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const StatusBadge({super.key, required this.label, required this.color});

  /// Pemetaan status -> warna, dipakai beberapa fitur.
  static Color warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'aktif':
      case 'disetujui':
      case 'selesai':
      case 'hadir':
        return AppColors.success;
      case 'pending_verification':
      case 'menunggu':
      case 'terkirim':
      case 'ditinjau':
      case 'diproses':
      case 'terjadwal':
        return AppColors.warning;
      case 'ditolak':
      case 'alpha':
      case 'dibatalkan':
        return AppColors.danger;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
