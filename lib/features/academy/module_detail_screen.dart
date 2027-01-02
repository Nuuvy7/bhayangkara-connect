import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/services/supabase_service.dart';
import 'quiz_screen.dart';

/// Detail modul pembelajaran — konten live dari Supabase.
class ModuleDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const ModuleDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final konten = data['konten'] as String? ?? '';
    final url = data['url'] as String?;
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
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        label: Text(data['kategori'] as String,
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.softGray,
                      ),
                      Chip(
                        label: Text(data['format'] as String,
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor: AppColors.softGray,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if ((data['deskripsi'] as String?)?.isNotEmpty ?? false)
                    Text(
                      data['deskripsi'] as String,
                      style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          color: AppColors.textPrimary),
                    ),
                  if (konten.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      konten,
                      style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.6,
                          color: AppColors.textPrimary),
                    ),
                  ],
                  if (url != null && url.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Buka tautan materi'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Reward: +${data['poin']} poin setelah lulus kuis.',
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
              MaterialPageRoute(
                  builder: (_) => QuizScreen(
                      moduleId: data['id'] as String,
                      judulModul: data['judul'] as String,
                      poinReward: data['poin'] as int)),
            ),
            icon: const Icon(Icons.quiz_outlined),
            label: const Text('Kerjakan Kuis'),
          ),
        ],
      ),
    );
  }
}
