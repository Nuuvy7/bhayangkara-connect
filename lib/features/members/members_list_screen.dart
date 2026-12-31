import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/mock_data.dart';
import '../../core/widgets/status_badge.dart';
// CATATAN KEAMANAN: akses halaman ini wajib divalidasi role di sisi server
// (RLS Supabase) saat backend aktif — menyembunyikan menu di UI saja
// tidak cukup, sesuai evaluasi Pamong.

/// Database anggota (untuk pengurus): pencarian + filter krida (PRD 3.2).
class MembersListScreen extends StatefulWidget {
  const MembersListScreen({super.key});

  @override
  State<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends State<MembersListScreen> {
  String _query = '';
  String? _krida;

  @override
  Widget build(BuildContext context) {
    final hasil = MockData.anggota.where((a) {
      final cocokQuery = _query.isEmpty ||
          (a['nama'] as String).toLowerCase().contains(_query.toLowerCase()) ||
          (a['nomor'] as String).toLowerCase().contains(_query.toLowerCase());
      final cocokKrida = _krida == null || a['krida'] == _krida;
      return cocokQuery && cocokKrida;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Database Anggota')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau nomor anggota...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [null, 'LANTAS', 'TIBMAS', 'P2B', 'TPTKP'].map((k) {
                final aktif = _krida == k;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(k ?? 'Semua Krida'),
                    selected: aktif,
                    onSelected: (_) => setState(() => _krida = k),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: aktif ? AppColors.white : AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: hasil.length,
              itemBuilder: (context, i) {
                final a = hasil[i];
                final pending = a['status'] == 'Pending';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: pending
                          ? AppColors.warning.withValues(alpha: 0.15)
                          : AppColors.navy.withValues(alpha: 0.1),
                      child: Text(
                        (a['nama'] as String)[0],
                        style: TextStyle(
                          color: pending ? AppColors.warning : AppColors.navy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    title: Text(a['nama'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(
                        '${a['nomor']} • ${a['krida']}',
                        style: const TextStyle(fontSize: 12)),
                    // TODO(backend): ketuk kartu -> verifikasi anggota
                    // via rpc_verify_member (hanya pengurus berwenang).
                    trailing: StatusBadge(
                      label: a['status'] as String,
                      color: pending
                          ? AppColors.warning
                          : AppColors.success,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
