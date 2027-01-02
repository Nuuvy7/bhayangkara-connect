import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Direktori anggota & fitur berteman: cari, tambah, dan lihat teman
/// sesama anggota. (UI dulu — relasi data menyusul di backend.)
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  // Mock: daftar teman saat ini dan anggota lain yang bisa diajak berteman.
  static final _teman = [
    {'nama': 'Dewi Anggraini', 'krida': 'TIBMAS', 'status_teman': 'Teman'},
    {'nama': 'Salsabila Putri', 'krida': 'LANTAS', 'status_teman': 'Teman'},
  ];

  static final _anggotaLain = [
    {'nama': 'Fajar Nugroho', 'krida': 'P2B', 'status_teman': 'Belum berteman'},
    {'nama': 'Andi Saputra', 'krida': 'TPTKP', 'status_teman': 'Belum berteman'},
    {'nama': 'Nadia Rahma', 'krida': 'TIBMAS', 'status_teman': 'Belum berteman'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teman Sesama Anggota')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SectionHeader(title: 'Temanku (${_teman.length})'),
          ..._teman.map((t) => _kartu(t, bisaTambah: false)),
          SectionHeader(title: 'Anggota Lain'),
          ..._anggotaLain.map((t) => _kartu(t, bisaTambah: true)),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Pertemanan hanya antar anggota terverifikasi dan dapat '
              'dilihat profil singkatnya saja. Data pribadi tetap dilindungi.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu(Map<String, dynamic> t, {required bool bisaTambah}) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.navySoft,
          child: Text(
            (t['nama'] as String)[0],
            style: const TextStyle(
                color: AppColors.gold, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(t['nama'] as String,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('Krida ${t['krida']}',
            style: const TextStyle(fontSize: 12)),
        trailing: bisaTambah
            ? FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content:
                        Text('Permintaan pertemanan ke ${t['nama']} terkirim.'),
                  ));
                },
                child: const Text('Tambah',
                    style: TextStyle(fontSize: 12)),
              )
            : const StatusBadge(
                label: 'Teman', color: AppColors.success),
      ),
    );
  }
}
