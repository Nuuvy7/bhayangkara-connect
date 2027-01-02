import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_controller.dart';

/// Pendaftaran anggota baru — akun akan berstatus menunggu verifikasi
/// oleh Dewan Saka/Pamong (lihat PRD 3.2).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _passC = TextEditingController();
  String? _pangkalan;

  // Daftar sekolah di wilayah Ranting Kebayoran Baru.
  static const _daftarPangkalan = [
    'SMKN 6 Jakarta',
    'SMAN 82 Jakarta',
    'SMKN 29 Jakarta',
    'SMKN 15 Jakarta',
    'SMA Negeri 46 Jakarta',
    'SMPN 73 Jakarta',
    'SMPN 85 Jakarta',
    'SMPN 97 Jakarta',
    'SDN Kebayoran Baru 01',
    'SDN Kebayoran Baru 06',
    'SDN Melawai 01',
    'SDN Gunung 02',
    'Lainnya / Umum',
  ];

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    ref.read(authControllerProvider.notifier).register(
          _namaC.text.trim(),
          _emailC.text.trim(),
          _phoneC.text.trim(),
          _pangkalan!,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pendaftaran Anggota')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _namaC,
                        decoration: const InputDecoration(
                            labelText: 'Nama Lengkap'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailC,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Email tidak valid'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneC,
                        keyboardType: TextInputType.phone,
                        decoration:
                            const InputDecoration(labelText: 'No. WhatsApp'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _pangkalan,
                        decoration: const InputDecoration(
                            labelText: 'Asal Pangkalan (Sekolah)'),
                        items: _daftarPangkalan
                            .map((p) => DropdownMenuItem(
                                value: p, child: Text(p)))
                            .toList(),
                        onChanged: (v) => setState(() => _pangkalan = v),
                        validator: (v) =>
                            v == null ? 'Pilih pangkalan' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passC,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Kata Sandi'),
                        validator: (v) => (v == null || v.length < 8)
                            ? 'Minimal 8 karakter'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _submit,
                child: const Text('Kirim Pendaftaran'),
              ),
              const SizedBox(height: 8),
              Text(
                'Akunmu akan aktif setelah diverifikasi oleh pengurus.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
