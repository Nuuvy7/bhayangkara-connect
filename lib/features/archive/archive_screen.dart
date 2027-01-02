import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';

/// Dokumentasi & E-Arsip: galeri album + arsip dokumen — data live.
class ArchiveScreen extends ConsumerWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arsip = ref.watch(arsipProvider).value ?? [];
    final album = ref.watch(albumProvider).value ?? [];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dokumentasi & E-Arsip'),
          bottom: TabBar(
            indicatorColor: AppColors.gold,
            indicatorWeight: 3,
            labelColor: AppColors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 13.5),
            tabs: const [Tab(text: 'Galeri'), Tab(text: 'Arsip Dokumen')],
          ),
        ),
        body: TabBarView(children: [
          // Galeri
          album.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada album. Unggah lewat panel pengurus.')),
                ])
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    const SectionHeader(title: 'Album Kegiatan'),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: album.length,
                      itemBuilder: (context, i) {
                        final a = album[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: AppColors.navy,
                                    borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(14)),
                                  ),
                                  child: const Icon(Icons.photo_library_outlined,
                                      color: AppColors.gold, size: 34),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a['judul'] as String,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${a['jumlah']} foto • ${a['kategori']}',
                                      style: TextStyle(
                                          fontSize: 10.5,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
          // Arsip dokumen
          arsip.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 120),
                  Center(child: Text('Belum ada dokumen arsip.')),
                ])
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    const SectionHeader(title: 'Arsip Dokumen Organisasi'),
                    ...arsip.map((d) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.folder_zip_outlined,
                                color: AppColors.navy),
                            title: Text(d['judul'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13.5)),
                            subtitle: Text(
                              '${d['kategori']} • ${d['tanggal']}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (d['visibilitas'] == 'Pengurus'
                                        ? AppColors.warning
                                        : AppColors.success)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                d['visibilitas'] as String,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: d['visibilitas'] == 'Pengurus'
                                      ? AppColors.warning
                                      : AppColors.success,
                                ),
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
        ]),
      ),
    );
  }
}
