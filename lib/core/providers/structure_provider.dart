import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/structure_service.dart';

/// Daftar struktur organisasi (auto-refresh setelah edit).
final strukturProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  return StructureService.ambilSemua();
});
