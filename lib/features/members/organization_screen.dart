import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_header.dart';

/// Struktur organisasi Saka Bhayangkara Ranting Kebayoran Baru:
/// pembina, pengurus harian, dan pemimpin krida.
class OrganizationScreen extends StatelessWidget {
  const OrganizationScreen({super.key});

  // Mock struktur — di backend diambil dari profiles (role & jabatan).
  // Struktur resmi (data nyata, Februari 2026).
  // TODO: saat backend matang, ambil dari profiles berdasarkan kolom jabatan.
  static final _struktur = [
    {
      'bagian': 'Pembina (Pamong)',
      'orang': [
        {'nama': 'Kak Warno', 'jabatan': 'Pamong Saka'},
      ],
    },
    {
      'bagian': 'Ketua Saka',
      'orang': [
        {'nama': 'Tasya Anggraeni', 'jabatan': 'Ketua Saka'},
      ],
    },
    {
      'bagian': 'Dewan Saka (Pengurus Harian)',
      'orang': [
        {'nama': 'Mayta Putri Kartika', 'jabatan': 'Sekretaris'},
        {'nama': 'Dinar Rahmawati', 'jabatan': 'Bendahara'},
        {'nama': 'Vincent Aditya', 'jabatan': 'Humas'},
      ],
    },
    {
      'bagian': 'Pemimpin Krida',
      'orang': [
        {'nama': 'Muhamad Jundi Al Hafidz', 'jabatan': 'Pimpin Krida P2B'},
        {'nama': 'Daffa', 'jabatan': 'Pimpin Krida LANTAS'},
        {'nama': '—', 'jabatan': 'Krida TIBMAS (belum ditetapkan)'},
        {'nama': '—', 'jabatan': 'Krida TPTKP (belum ditetapkan)'},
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
