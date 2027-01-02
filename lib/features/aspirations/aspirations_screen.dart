import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Aspirasi Anggota: kirim & pantau tindak lanjut — data live.
class AspirationsScreen extends ConsumerWidget {
  const AspirationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(aspirasiProvider).value ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('Aspirasi Anggota')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.gold,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AspirationFormScreen()),
        ),
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Kirim Aspirasi'),
      ),
      body: RefreshIndicator(
        color: AppColors.navy,
        onRefresh: () async => ref.invalidate(aspirasiProvider),
        child: list.isEmpty
            ? ListView(children: const [
                SizedBox(height: 120),
                Center(child: Text('Belum ada aspirasi terkirim.')),
              ])
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 80),
                children: [
                  const SectionHeader(title: 'Riwayat Aspirasiku'),
                  ...list.map((a) => Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      a['judul'] as String,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(
                                    label: a['status'] as String,
                                    color: StatusBadge.warnaStatus(
                                        (a['status'] as String).replaceAll(' ', '_')),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${a['kategori']} • ${a['tanggal']}',
                                style: TextStyle(
                                    fontSize: 11.5, color: Colors.grey.shade600),
                              ),
                              if ((a['balasan'] as String).isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.softGray,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Tindak lanjut: ${a['balasan']}',
                                    style: const TextStyle(
                                        fontSize: 12, fontStyle: FontStyle.italic),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      )),
                ],
              ),
      ),
    );
  }
}

class AspirationFormScreen extends ConsumerStatefulWidget {
  const AspirationFormScreen({super.key});

  @override
  ConsumerState<AspirationFormScreen> createState() => _AspirationFormScreenState();
}

class _AspirationFormScreenState extends ConsumerState<AspirationFormScreen> {
  String _kategori = 'kritik_saran';
  bool _anonim = false;
  bool _kirim = false;
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();

  static const _kategoriList = {
    'kritik_saran': 'Kritik & Saran',
    'evaluasi_kegiatan': 'Evaluasi Kegiatan',
    'usulan_proker': 'Usulan Proker',
    'laporan_internal': 'Laporan Internal',
  };

  Future<void> _submit() async {
    if (_judulC.text.isEmpty || _isiC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Judul dan isi wajib diisi.')));
      return;
    }
    setState(() => _kirim = true);
    try {
      await kirimAspirasi(
          kategori: _kategori, judul: _judulC.text.trim(), isi: _isiC.text.trim(), anonim: _anonim);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Aspirasi terkirim. Status awal: Terkirim.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Gagal mengirim aspirasi.'),
          backgroundColor: AppColors.danger));
    }
    if (mounted) setState(() => _kirim = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirim Aspirasi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Aspirasimu ditujukan kepada Dewan Saka & Pamong Saka. '
              'Sampaikan dengan bahasa yang santun — seluruh pesan '
              'dimoderasi agar komunikasi tetap sehat.',
              style: TextStyle(fontSize: 12, height: 1.4),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kategori',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _kategoriList.entries.map((e) {
                      final aktif = e.key == _kategori;
                      return ChoiceChip(
                        label: Text(e.value, style: const TextStyle(fontSize: 11.5)),
                        selected: aktif,
                        onSelected: (_) => setState(() => _kategori = e.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _judulC,
                    decoration: const InputDecoration(labelText: 'Judul Aspirasi'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _isiC,
                    maxLines: 6,
                    decoration: const InputDecoration(
                      labelText: 'Isi / Uraian',
                      hintText: 'Sampaikan dengan bahasa yang santun dan jelas...',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Kirim sebagai anonim',
                        style: TextStyle(fontSize: 13.5)),
                    subtitle: const Text('Identitasmu disembunyikan dari Dewan Saka.',
                        style: TextStyle(fontSize: 11.5)),
                    value: _anonim,
                    activeColor: AppColors.navy,
                    onChanged: (v) => setState(() => _anonim = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _kirim ? null : _submit,
            child: _kirim
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                : const Text('Kirim'),
          ),
        ],
      ),
    );
  }
}
