import 'package:flutter/material.dart';

/// Formulir pengajuan izin/sakit untuk sebuah kegiatan (PRD 3.3).
class LeaveRequestScreen extends StatefulWidget {
  final String eventTitle;
  const LeaveRequestScreen({super.key, required this.eventTitle});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  String _jenis = 'Izin';
  final _alasanC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Izin')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kegiatan: ${widget.eventTitle}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  const Text('Jenis Pengajuan',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Row(
                    children: [
                      Radio<String>(
                        value: 'Izin',
                        groupValue: _jenis,
                        onChanged: (v) => setState(() => _jenis = v!),
                      ),
                      const Text('Izin'),
                      Radio<String>(
                        value: 'Sakit',
                        groupValue: _jenis,
                        onChanged: (v) => setState(() => _jenis = v!),
                      ),
                      const Text('Sakit'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _alasanC,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Alasan',
                      hintText: 'Tuliskan alasan ketidakhadiranmu...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.attach_file),
                    label: const Text('Lampirkan Bukti (opsional)'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'Pengajuan $_jenis terkirim. Status: Menunggu persetujuan.'),
              ));
            },
            child: const Text('Kirim Pengajuan'),
          ),
        ],
      ),
    );
  }
}
