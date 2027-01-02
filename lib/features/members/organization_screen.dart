import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_header.dart';

/// Struktur organisasi Saka Bhayangkara Ranting Kebayoran Baru:
/// pembina, pengurus harian, dan pemimpin krida.
class OrganizationScreen extends StatelessWidget {
  const OrganizationScreen({super.key});

  // Mock struktur — di backend diambil dari profiles (role & jabatan).
  static final _struktur = [
    {
      'bagian': 'Pembina (Pamong)',
      'orang': [
        {'nama': 'AKP Sumarno, S.H.', 'jabatan': 'Pamong Saka'},
      ],
    },
    {
      'bagian': 'Dewan Saka (Pengurus Harian)',
      'orang': [
        {'nama': 'Bayu Setiawan', 'jabatan': 'Ketua Dewan Saka'},
        {'nama': 'Citra Maharani', 'jabatan': 'Sekretaris'},
        {'nama': 'Rendi Kusuma', 'jabatan': 'Bendahara'},
      ],
    },
    {
      'bagian': 'Pemimpin Krida',
      'orang': [
        {'nama': 'Galih Prasetyo', 'jabatan': 'Pimpin Krida LANTAS'},
        {'nama': 'Wulan Sari', 'jabatan': 'Pimpin Krida TIBMAS'},
        {'nama': 'Yoga Aditya', 'jabatan': 'Pimpin Krida P2B'},
        {'nama': 'Intan Permata', 'jabatan': 'Pimpin Krida TPTKP'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Struktur Organisasi')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: _struktur.map((s) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: s['bagian'] as String),
            ...(s['orang'] as List<Map<String, dynamic>>).map((o) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.navySoft,
                  child: Icon(Icons.person_outline, color: AppColors.gold),
                ),
                title: Text(o['nama'] as String,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text(o['jabatan'] as String,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ),
            )),
          ],
        )).toList(),
      ),
    );
  }
}
