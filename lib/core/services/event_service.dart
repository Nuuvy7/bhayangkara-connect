import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import 'supabase_service.dart';

/// Operasi kegiatan & presensi QR.
/// Tulis hanya lewat RPC server-side (anti-manipulasi) sesuai AGENTS.md §4.
class EventService {
  static SupabaseClient get _c => SupabaseService.client;

  /// Buat kegiatan baru (admin). Mengembalikan id kegiatan.
  static Future<String> buatKegiatan({
    required String judul,
    required String deskripsi,
    required String tipe,
    required String lokasi,
    required DateTime mulai,
    required DateTime selesai,
    int poinReward = 10,
    int? kuota,
  }) async {
    final res = await _c.from('events').insert({
      'title': judul,
      'description': deskripsi,
      'event_type': tipe,
      'status': 'terjadwal',
      'location_name': lokasi,
      'start_at': mulai.toUtc().toIso8601String(),
      'end_at': selesai.toUtc().toIso8601String(),
      'points_reward': poinReward,
      'max_participants': kuota,
      'created_by': SupabaseService.currentUserId,
    }).select('id').single();
    return res['id'] as String;
  }

  /// Buka sesi QR presensi: token mentah dibuat di klien, DB menyimpan hash.
  /// TTL menit (default 5) — QR dinamis anti-foto sesuai desain BRD.
  static Future<String> bukaSesiQR(String eventId, {int ttlMenit = 5}) async {
    // Token mentah acak 24 karakter — hanya tampil sekali di perangkat panitia.
    final token = _tokenAcak(24);
    await _c.rpc('rpc_create_qr_session',
        params: {'p_event_id': eventId, 'p_raw_token': token, 'p_ttl_minutes': ttlMenit});
    return token;
  }

  /// Anggota scan: check-in via RPC (server memvalidasi hash + jendela waktu).
  static Future<Map<String, dynamic>> checkIn(String eventId, String qrToken) async {
    final res = await _c.rpc('rpc_check_in_with_qr',
        params: {'p_event_id': eventId, 'p_qr_token': qrToken});
    return Map<String, dynamic>.from(res as Map);
  }

  /// Daftar peserta terdaftar sebuah kegiatan (admin).
  static Future<List<Map<String, dynamic>>> daftarHadir(String eventId) async {
    final rows = await _c.from('attendance_records')
        .select('status, profiles(full_name, nomor_anggota)')
        .eq('event_id', eventId);
    return (rows as List).map((r) => {
      'nama': (r['profiles'] as Map<String, dynamic>?)?['full_name'] ?? '-',
      'nomor': (r['profiles'] as Map<String, dynamic>?)?['nomor_anggota'] ?? '-',
      'status': r['status'],
    } as Map<String, dynamic>).toList();
  }

  static String _tokenAcak(int len) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rnd = DateTime.now().microsecondsSinceEpoch;
    return String.fromCharCodes(List.generate(len, (i) =>
        chars.codeUnitAt((rnd * (i + 7)) % chars.length)));
  }
}
