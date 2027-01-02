import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import 'module_detail_screen.dart';

/// Akademi Bhayangkara: katalog materi live + progres.
class AcademyScreen extends ConsumerStatefulWidget {
  const AcademyScreen({super.key});

  @override
  ConsumerState<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends ConsumerState<AcademyScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(modulProvider).value ?? [];
    final selesai = semua.where((m) => m['progres'] == 1.0).length;
    final kategoriList = semua.map((m) => m['kategori'] as String).toSet().toList();
    final list = _filter == null
        ? semua
        : semua.where((m) => m['kategori'] == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Akademi Bhayangkara')),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () async => ref.invalidate(modulProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Card(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Progres Belajarmu',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: semua.isEmpty ? 0 : selesai / semua.length,
                        minHeight: 8,
                        backgroundColor: AppColors.softGray,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$selesai dari ${semua.length} modul diselesaikan',
                      style: const TextStyle(
                          fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                children: [
                  _chip(null, 'Semua'),
                  ...kategoriList.map((k) => _chip(k, k)),
                ],
              ),
            ),
            const SectionHeader(title: 'Katalog Materi'),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                    child: Text('Belum ada materi dipublikasikan.',
                        style: TextStyle(fontSize: 12.5))),
              )
            else
              ...list.map((m) => Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.navy.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          m['format'] == 'VIDEO'
                              ? Icons.play_circle_outline
                              : m['format'] == 'ARTIKEL'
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
                          const SizedBox(height: 2),
                          Text(m['kategori'] as String,
                              style: TextStyle(
                                  fontSize: 10.5, color: Colors.grey.shade600)),
                          Text(
                            '${m['durasi']} • +${m['poin']} poin',
                            style: TextStyle(
                                fontSize: 10.5, color: Colors.grey.shade600),
                          ),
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
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${((m['progres'] as double) * 100).round()}%',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                          if ((m['progres'] as double) > 0 && m['progres'] != 1.0)
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: StatusBadge(
                                  label: 'Berjalan', color: AppColors.warning),
                            ),
                        ],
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
      ),
    );
  }

  Widget _chip(String? kategori, String label) {
    final aktif = _filter == kategori;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label, overflow: TextOverflow.ellipsis),
        selected: aktif,
        onSelected: (_) => setState(() => _filter = kategori),
        labelStyle: TextStyle(
          fontSize: 11,
          color: aktif ? AppColors.white : AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
