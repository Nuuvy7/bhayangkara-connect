import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/data_repository.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';

/// Verifikasi anggota baru: terbitkan nomor anggota + tetapkan krida,
/// dijalankan via RPC transaksional rpc_verify_member (server-side).
class MemberVerificationScreen extends ConsumerStatefulWidget {
  const MemberVerificationScreen({super.key});

  @override
  ConsumerState<MemberVerificationScreen> createState() =>
      _MemberVerificationScreenState();
}

class _MemberVerificationScreenState
    extends ConsumerState<MemberVerificationScreen> {
  bool _memproses = false;

  Future<void> _verifikasi(Map<String, dynamic> a) async {
    final kridaList = await ref.read(daftarKridaProvider.future);
    if (!mounted) return;
    String? kridaPilihan = a['krida'] == '-' ? null : kridaList.firstWhere((k) => k['code'] == a['krida'], orElse: () => kridaList.first)['id'];
    final nomorC = TextEditingController(text: 'SB-KBY-2026-');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Verifikasi ${a['nama']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomorC,
              decoration: const InputDecoration(
                  labelText: 'Nomor Anggota', hintText: 'SB-KBY-2026-0160'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: kridaPilihan,
              decoration: const InputDecoration(labelText: 'Krida'),
              items: kridaList
                  .map((k) => DropdownMenuItem(
                      value: k['id'] as String,
                      child: Text('${k['code']} — ${k['name']}')))
                  .toList(),
              onChanged: (v) => kridaPilihan = v,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Verifikasi')),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    setState(() => _memproses = true);
    try {
      await verifikasiAnggota(
        userId: a['id'] as String,
        nomorAnggota: nomorC.text.trim(),
        kridaId: kridaPilihan,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${a['nama']} berhasil diverifikasi & diaktifkan.'),
        backgroundColor: AppColors.success,
      ));
      ref.invalidate(anggotaPendingProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal verifikasi: kemungkinan akunmu tidak berwenang, '
            'atau nomor anggota sudah dipakai.'),
        backgroundColor: AppColors.danger,
      ));
    }
    if (mounted) setState(() => _memproses = false);
  }

  @override
  Widget build(BuildContext context) {
    final pending = ref.watch(anggotaPendingProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Anggota')),
      body: _memproses
          ? const Center(child: CircularProgressIndicator())
          : pending.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline,
                          size: 44, color: AppColors.danger),
                      const SizedBox(height: 12),
                      const Text(
                        'Tidak dapat memuat antrean verifikasi.\n'
                        'Pastikan akunmu memiliki peran pengurus.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              data: (list) => list.isEmpty
                  ? const Center(
                      child: Text('Tidak ada anggota menunggu verifikasi.'))
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        const SectionHeader(
                            title: 'Antrean Pendaftaran Baru'),
                        ...list.map((a) => Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      AppColors.warning.withValues(alpha: 0.15),
                                  child: Text((a['nama'] as String)[0],
                                      style: const TextStyle(
                                          color: AppColors.warning,
                                          fontWeight: FontWeight.w700)),
                                ),
                                title: Text(a['nama'] as String,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                                subtitle: Text(
                                    '${a['email']}\nKrida saat ini: ${a['krida']}',
                                    style: const TextStyle(fontSize: 12)),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const StatusBadge(
                                        label: 'Pending',
                                        color: AppColors.warning),
                                    IconButton(
                                      icon: const Icon(Icons.check_circle_outline,
                                          color: AppColors.success),
                                      tooltip: 'Verifikasi',
                                      onPressed: () => _verifikasi(a),
                                    ),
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
