import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/section_header.dart';
import 'module_detail_screen.dart';

/// Akademi Bhayangkara: katalog materi + progres (PRD 3.5).
class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akademi Bhayangkara')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Ringkasan progres
          Card(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Progres Belajarmu',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: 0.3,
                            minHeight: 8,
                            backgroundColor: AppColors.softGray,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '1 dari 4 modul diselesaikan • 2 kuis lulus',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader(title: 'Katalog Materi'),
          ...MockData.modul.map((m) => Card(
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      m['format'] == 'Video'
                          ? Icons.play_circle_outline
                          : m['format'] == 'Artikel'
                              ? Icons.article_outlined
                              : Icons.picture_as_pdf_outlined,
                      color: AppColors.navy,
                    ),
                  ),
                  title: Text(m['judul'] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${m['kategori']} • +${m['poin']} poin',
                          style: const TextStyle(fontSize: 11.5)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: m['progres'] as double,
                          minHeight: 5,
                          backgroundColor: AppColors.softGray,
                          color: m['progres'] == 1.0
                              ? AppColors.success
                              : AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  trailing: Text(
                    '${((m['progres'] as double) * 100).round()}%',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ModuleDetailScreen(data: m)),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
