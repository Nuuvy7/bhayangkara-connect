import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/section_header.dart';

/// Saka Point: total, riwayat transaksi, dan badge (PRD 3.9).
class PointsScreen extends StatelessWidget {
  const PointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = MockData.profil;
    return Scaffold(
      appBar: AppBar(title: const Text('Saka Point & Penghargaan')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Kartu total poin
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyDark, AppColors.navy],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold, width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.stars, color: AppColors.gold, size: 40),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p['poin']} Poin',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Total terverifikasi • Peringkat 5 dari 46 anggota',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SectionHeader(title: 'Badge Pencapaian'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: MockData.badges.take(4).map((b) {
                final tercapai = b['tercapai'] as bool;
                return Expanded(
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tercapai
                              ? AppColors.gold.withValues(alpha: 0.15)
                              : Colors.grey.shade200,
                          border: Border.all(
                            color: tercapai ? AppColors.gold : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          tercapai ? Icons.military_tech : Icons.lock_outline,
                          color: tercapai ? AppColors.goldSoft : Colors.grey,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b['nama'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: tercapai
                              ? AppColors.textPrimary
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          SectionHeader(title: 'Riwayat Poin'),
          ...MockData.transaksiPoin.map((t) {
            final poin = t['poin'] as int;
            return Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.receipt_long_outlined,
                      color: AppColors.navy, size: 22),
                ),
                title: Text(t['keterangan'] as String,
                    style: const TextStyle(fontSize: 13.5)),
                subtitle: Text(t['tanggal'] as String,
                    style: const TextStyle(fontSize: 11.5)),
                trailing: Text(
                  '+$poin',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
