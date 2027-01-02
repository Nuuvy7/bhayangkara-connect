import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import 'supabase_service.dart';

/// Struktur organisasi — dibaca semua anggota, diubah Super Admin (RLS).
/// Tabel: organizational_structure (section, name, position, order_index).
class StructureService {
  static SupabaseClient get _c => SupabaseService.client;
  static bool get _aktif => AppConfig.isSupabaseConfigured;

  static Future<List<Map<String, dynamic>>> ambilSemua() async {
    if (!_aktif) return _fallback;
    try {
      final rows = await _c
          .from('organizational_structure')
          .select('id, section, name, position, order_index')
          .eq('is_active', true);
      final list = (rows as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      // Urutan bagian FIXED: Pamong > Ketua Saka > BPH (Dewan) > Krida.
      const urutanBagian = ['Pamong', 'Ketua Saka', 'Dewan Saka', 'Pemimpin Krida'];
      list.sort((a, b) {
        final ia = urutanBagian.indexOf(a['section'] as String);
        final ib = urutanBagian.indexOf(b['section'] as String);
        final ka = ia < 0 ? 99 : ia;
        final kb = ib < 0 ? 99 : ib;
        if (ka != kb) return ka.compareTo(kb);
        return ((a['order_index'] ?? 99) as int).compareTo((b['order_index'] ?? 99) as int);
      });
      return list.isEmpty ? _fallback : list;
    } catch (_) {
      // Tabel belum dibuat -> tampilkan data awal statis.
      return _fallback;
    }
  }

  static Future<void> tambah({
    required String section,
    required String name,
    required String position,
    required int orderIndex,
  }) async {
    await _c.from('organizational_structure').insert({
      'section': section,
      'name': name,
      'position': position,
      'order_index': orderIndex,
      'updated_by': SupabaseService.currentUserId,
    });
  }

  static Future<void> ubah({
    required String id,
    required String name,
    required String position,
  }) async {
    await _c.from('organizational_structure').update({
      'name': name,
      'position': position,
      'updated_by': SupabaseService.currentUserId,
    }).eq('id', id);
  }

  static Future<void> hapus(String id) async {
    await _c.from('organizational_structure').delete().eq('id', id);
  }

  // Data awal bila tabel belum tersedia (mode uji).
  static const _fallback = [
    {'section': 'Pamong', 'name': 'Kak Warno', 'position': 'Pamong Saka'},
    {'section': 'Ketua Saka', 'name': 'Tasya Anggraeni', 'position': 'Ketua Saka'},
    {'section': 'Dewan Saka', 'name': 'Mayta Putri Kartika', 'position': 'Sekretaris'},
    {'section': 'Dewan Saka', 'name': 'Dinar Rahmawati', 'position': 'Bendahara'},
    {'section': 'Dewan Saka', 'name': 'Muhamad Jundi Al Hafidz', 'position': 'Humas'},
    {'section': 'Pemimpin Krida', 'name': '—', 'position': 'Krida LANTAS (belum ditetapkan)'},
    {'section': 'Pemimpin Krida', 'name': '—', 'position': 'Krida TIBMAS (belum ditetapkan)'},
    {'section': 'Pemimpin Krida', 'name': '—', 'position': 'Krida P2B (belum ditetapkan)'},
    {'section': 'Pemimpin Krida', 'name': '—', 'position': 'Krida TPTKP (belum ditetapkan)'},
  ];
}
