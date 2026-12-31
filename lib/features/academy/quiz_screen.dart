import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Kuis pilihan ganda — penilaian dilakukan di server saat backend aktif
/// (rpc_submit_quiz), jawaban benar tidak pernah dikirim ke klien.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _indexSoal = 0;
  int? _jawaban;
  bool _selesai = false;

  // Mock soal — di backend nanti diambil via rpc_get_quiz_questions.
  static const _soal = [
    {
      'tanya': 'Kepanjangan dari Saka Bhayangkara adalah...',
      'opsi': [
        'Saka Bhayangkara Keluarga',
        'Saka Bhayangkara Kepolisian Republik Indonesia',
        'Saka Bakti Karya',
        'Saka Wira Kartika',
      ],
    },
    {
      'tanya': 'Berapa jumlah Krida resmi di Saka Bhayangkara?',
      'opsi': ['2', '3', '4', '5'],
    },
    {
      'tanya': 'Krida yang membidang keselamatan lalu lintas adalah...',
      'opsi': ['TIBMAS', 'LANTAS', 'P2B', 'TPTKP'],
    },
  ];

  void _jawabDanLanjut() {
    if (_jawaban == null) return;
    if (_indexSoal < _soal.length - 1) {
      setState(() {
        _indexSoal++;
        _jawaban = null;
      });
    } else {
      setState(() => _selesai = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_selesai) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil Kuis')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.emoji_events_outlined,
                    size: 72, color: AppColors.gold),
                const SizedBox(height: 16),
                const Text(
                  'Kuis Selesai!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const Text(
                  'Skor simulasi: 100 • LULUS\n+15 Saka Point (mock)',
                  textAlign: TextAlign.center,
                  style: TextStyle(height: 1.5),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali ke Modul'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final soal = _soal[_indexSoal];
    return Scaffold(
      appBar: AppBar(
        title: Text('Kuis ${_indexSoal + 1}/${_soal.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_indexSoal + 1) / _soal.length,
            backgroundColor: AppColors.softGray,
            color: AppColors.navy,
          ),
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    soal['tanya'] as String,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  ...(soal['opsi'] as List<String>).asMap().entries.map(
                        (e) => RadioListTile<int>(
                          value: e.key,
                          groupValue: _jawaban,
                          onChanged: (v) => setState(() => _jawaban = v),
                          title: Text(e.value,
                              style: const TextStyle(fontSize: 13.5)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _jawaban == null ? null : _jawabDanLanjut,
            child: Text(
                _indexSoal == _soal.length - 1
                    ? 'Kirim Jawaban'
                    : 'Lanjut',
            ),
          ),
        ],
      ),
    );
  }
}
