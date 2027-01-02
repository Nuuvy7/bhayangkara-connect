import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';

/// Saka Point: total, riwayat transaksi, dan badge — data live.
class PointsScreen extends ConsumerWidget {
  const PointsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stat = ref.watch(statistikProvider).value;
    final riwayat = ref.watch(riwayatPoinProvider).value ?? [];
    final badges = ref.watch(badgeSayaProvider).value ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Saka Point & Penghargaan')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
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
                      '${stat?['poin'] ?? 0} poin',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${stat?['badge'] ?? 0} badge tercapai',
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

          const SectionHeader(title: 'Badge Pencapaian'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: badges.map((b) {
                final tercapai = b['tercapai'] == true;
                return SizedBox(
                  width: 76,
                  child: Column(
                    children: [
                      Container(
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

          const SectionHeader(title: 'Riwayat Poin'),
          if (riwayat.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                  child: Text('Belum ada transaksi poin.',
                      style: TextStyle(fontSize: 12.5))),
            )
          else
            ...riwayat.map((t) {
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
                    poin > 0 ? '+$poin' : '$poin',
                    style: TextStyle(
                      color: poin > 0 ? AppColors.success : AppColors.danger,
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
