import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/supabase_service.dart';

/// Kuis live: soal via rpc_get_quiz_questions (tanpa kunci jawaban),
/// penilaian server via rpc_submit_quiz — anti-curang sesuai desain.
class QuizScreen extends StatefulWidget {
  final String moduleId;
  final String judulModul;
  final int poinReward;
  const QuizScreen({
    super.key,
    required this.moduleId,
    required this.judulModul,
    required this.poinReward,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<Map<String, dynamic>> _soal = [];
  String? _quizId;
  String? _error;
  bool _memuat = true;
  int _index = 0;
  final Map<String, int> _jawaban = {};
  Map<String, dynamic>? _hasil;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      // 1. Cari quiz yang dipublikasikan untuk modul ini
      final quizRows = await SupabaseService.client
          .from('quizzes')
          .select('id, title, max_attempts, passing_score')
          .eq('module_id', widget.moduleId)
          .eq('is_published', true)
          .limit(1);
      if ((quizRows as List).isEmpty) {
        setState(() {
          _error = 'Kuis untuk modul ini belum tersedia.';
          _memuat = false;
        });
        return;
      }
      final quiz = quizRows.first;
      _quizId = quiz['id'];
      // 2. Soal via RPC (tanpa kunci jawaban)
      final soalRows = await SupabaseService.client
          .rpc('rpc_get_quiz_questions', params: {'p_quiz_id': quiz['id']});
      setState(() {
        _soal = (soalRows as List)
            .map((s) => Map<String, dynamic>.from(s as Map))
            .toList();
        _memuat = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat kuis. Coba lagi nanti.';
        _memuat = false;
      });
    }
  }

  Future<void> _kirim() async {
    setState(() => _memuat = true);
    try {
      final res = await SupabaseService.client.rpc('rpc_submit_quiz',
          params: {'p_quiz_id': _quizId, 'p_answers': _jawaban});
      setState(() {
        _hasil = Map<String, dynamic>.from(res as Map);
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString().contains('percobaan')
            ? 'Batas percobaan kuis tercapai.'
            : 'Gagal mengirim jawaban.'),
        backgroundColor: AppColors.danger,
      ));
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat && _hasil == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_hasil != null) {
      final lulus = _hasil!['is_passed'] == true;
      final skor = _hasil!['score'];
      final poin = _hasil!['points_awarded'] ?? 0;
      return Scaffold(
        appBar: AppBar(title: const Text('Hasil Kuis')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  lulus ? Icons.emoji_events_outlined : Icons.info_outline,
                  size: 72,
                  color: lulus ? AppColors.gold : AppColors.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  lulus ? 'LULUS!' : 'Belum Lulus',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Skor: $skor\n${lulus && poin > 0 ? '+$poin Saka Point!' : ''}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_error != null || _soal.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error ?? 'Kuis belum memiliki soal.',
                textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final soal = _soal[_index];
    final opsi = (soal['options'] as List).cast<String>();
    final terakhir = _index == _soal.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text('Kuis ${_index + 1}/${_soal.length}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_index + 1) / _soal.length,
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
                    soal['question_text'] as String,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  ...opsi.asMap().entries.map(
                        (e) => RadioListTile<int>(
                          value: e.key,
                          groupValue: _jawaban[soal['id'] as String],
                          onChanged: (v) =>
                              setState(() => _jawaban[soal['id'] as String] = v!),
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
            onPressed: _jawaban[soal['id']] == null
                ? null
                : () {
                    if (terakhir) {
                      _kirim();
                    } else {
                      setState(() => _index++);
                    }
                  },
            child: Text(_memuat ? 'Menilai...' : (terakhir ? 'Kirim Jawaban' : 'Lanjut')),
          ),
        ],
      ),
    );
  }
}
