import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Aspirasi Anggota: kirim & pantau tindak lanjut (PRD 3.7).
class AspirationsScreen extends StatelessWidget {
  const AspirationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
      body: ListView(
        padding: const EdgeInsets.only(bottom: 80),
        children: [
          SectionHeader(title: 'Riwayat Aspirasiku'),
          ...MockData.aspirasi.map((a) => Card(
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
                                (a['status'] as String).toLowerCase()),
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
    );
  }
}

/// Formulir penyampaian aspirasi (kritik/saran/evaluasi/usulan).
class AspirationFormScreen extends StatefulWidget {
  const AspirationFormScreen({super.key});

  @override
  State<AspirationFormScreen> createState() => _AspirationFormScreenState();
}

class _AspirationFormScreenState extends State<AspirationFormScreen> {
  String _kategori = 'Kritik & Saran';
  bool _anonim = false;
  final _judulC = TextEditingController();
  final _isiC = TextEditingController();

  static const _kategoriList = [
    'Kritik & Saran',
    'Evaluasi Kegiatan',
    'Usulan Proker',
    'Laporan Internal',
  ];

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
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _kategoriList.map((k) {
                      final aktif = k == _kategori;
                      return ChoiceChip(
                        label: Text(k, style: const TextStyle(fontSize: 11.5)),
                        selected: aktif,
                        onSelected: (_) => setState(() => _kategori = k),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _judulC,
                    decoration:
                        const InputDecoration(labelText: 'Judul Aspirasi'),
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
                    subtitle: const Text(
                        'Identitasmu disembunyikan dari Dewan Saka.',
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
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:
                    Text('Aspirasi terkirim. Status awal: Terkirim.'),
              ));
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }
}
