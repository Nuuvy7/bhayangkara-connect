import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'quiz_screen.dart';

/// Detail modul pembelajaran + tombol menuju kuis (PRD 3.5).
class ModuleDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const ModuleDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(data['judul'] as String)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text(data['kategori'] as String,
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.softGray,
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(data['format'] as String,
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.softGray,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Materi ini membahas dasar-dasar sesuai kurikulum '
                    'Saka Bhayangkara. Baca teliti, lalu kerjakan kuis '
                    'di akhir modul untuk mendapat Saka Point.',
                    style: TextStyle(
                        fontSize: 13.5, height: 1.5, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Reward: +${data['poin']} poin setelah lulus kuis (batas 3 percobaan).',
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.goldText,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const QuizScreen()),
            ),
            icon: const Icon(Icons.quiz_outlined),
            label: const Text('Kerjakan Kuis'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.open_in_new),
            label: Text('Buka Materi (${data['format']})'),
          ),
        ],
      ),
    );
  }
}
