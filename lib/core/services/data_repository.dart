import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../utils/formatters.dart';
import '../data/mock_data.dart';
import 'supabase_service.dart';

/// Repository data: mengambil data asli dari Supabase dan menormalisasinya
/// ke bentuk map yang sama dengan MockData agar UI tidak berubah drastis.
/// Jika Supabase belum dikonfigurasi / gagal, otomatis jatuh ke data mock.

const _peranPengurus = ['super_admin', 'pamong', 'dewan_saka', 'pemimpin_krida'];

bool apakahPengurus(Map<String, dynamic>? profil) =>
    _peranPengurus.contains(profil?['role']);

// ---------- Profil saya ----------
Future<Map<String, dynamic>> _ambilProfilSaya() async {
  final res = await SupabaseService.client
      .from('profiles')
      .select('*, krida:krida_id(code, name), pangkalan:pangkalan_id(name)')
      .eq('id', SupabaseService.currentUserId!)
      .maybeSingle();
  if (res == null) throw Exception('Profil tidak ditemukan');
  final k = (res['krida'] as Map<String, dynamic>?);
  final p = (res['pangkalan'] as Map<String, dynamic>?);
  return {
    'nama': res['full_name'] ?? 'Anggota',
    'nomor': res['nomor_anggota'] ?? 'Belum diterbitkan',
    'krida': k != null ? k['name'] : 'Belum ditentukan',
    'pangkalan': p != null ? p['name'] : 'Belum diisi',
    'status': (res['status'] == 'aktif')
        ? 'Aktif'
        : (res['status'] == 'pending_verification' ? 'Menunggu Verifikasi' : 'Nonaktif'),
    'role': res['role'],
    'poin': 0, // TODO: dari view v_member_point_totals
    'token_kartu': res['digital_card_token'] ?? '',
  };
}

final profilSayaProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  if (!AppConfig.isSupabaseConfigured || SupabaseService.currentUserId == null) {
    return MockData.profil; // mode uji UI
  }
  try {
    return await _ambilProfilSaya();
  } catch (_) {
    return MockData.profil; // fallback agar UI tetap tampil
  }
});

// ---------- Pengumuman ----------
final pengumumanProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!AppConfig.isSupabaseConfigured) return MockData.pengumuman;
  try {
    final rows = await SupabaseService.client
        .from('announcements')
        .select('title, body, published_at')
        .order('published_at', ascending: false)
        .limit(5);
    final list = (rows as List).map((r) => {
      'judul': r['title'],
      'isi': r['body'],
      'tanggal': Formatters.tanggal(DateTime.parse(r['published_at']).toLocal()),
    }).toList();
    return list.isEmpty ? MockData.pengumuman : list.cast<Map<String, dynamic>>();
  } catch (_) {
    return MockData.pengumuman;
  }
});

// ---------- Kegiatan terdekat ----------
final kegiatanProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!AppConfig.isSupabaseConfigured) return MockData.kegiatan;
  try {
    final rows = await SupabaseService.client
        .from('events')
        .select('id, title, event_type, status, start_at, end_at, location_name, points_reward')
        .neq('status', 'draft')
        .order('start_at', ascending: true)
        .limit(10);
    final list = (rows as List).map((r) {
      final mulai = DateTime.parse(r['start_at']).toLocal();
      final selesai = DateTime.parse(r['end_at']).toLocal();
      final tipe = r['event_type'] as String;
      final tipeLabel = switch (tipe) {
        'latihan_rutin' => 'Latihan Rutin',
        'kegiatan' => 'Acara Khusus',
        'rapat' => 'Rapat',
        'sosialisasi' => 'Sosialisasi',
        'pelatihan' => 'Pelatihan',
        _ => tipe,
      };
      return {
        'id': r['id'],
        'judul': r['title'],
        'tipe': tipeLabel,
        'tanggal': Formatters.hari(mulai) + ', ' + Formatters.tanggal(mulai),
        'jam': '${mulai.hour.toString().padLeft(2, '0')}.${mulai.minute.toString().padLeft(2, '0')} - '
            '${selesai.hour.toString().padLeft(2, '0')}.${selesai.minute.toString().padLeft(2, '0')}',
        'lokasi': r['location_name'] ?? '-',
        'peserta': 0,
        'max': 40,
        'poin': r['points_reward'] ?? 10,
        'pengurus': false,
        'terdaftarSaya': false,
        'status': 'Terjadwal',
        'tanggal_dt': mulai,
      } as Map<String, dynamic>;
    }).toList();
    return list.isEmpty ? MockData.kegiatan : list;
  } catch (_) {
    return MockData.kegiatan;
  }
});

// ---------- Admin: daftar anggota & verifikasi ----------
final anggotaPendingProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final rows = await SupabaseService.client
      .from('profiles')
      .select('id, full_name, email, phone, status, krida:krida_id(code)')
      .eq('status', 'pending_verification')
      .order('created_at', ascending: true);
  return (rows as List)
      .map((r) => {
    'id': r['id'],
    'nama': r['full_name'],
    'email': r['email'],
    'krida': (r['krida'] as Map<String, dynamic>?)?['code'] ?? '-',
  } as Map<String, dynamic>)
      .toList();
});

final daftarKridaProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final rows = await SupabaseService.client.from('krida').select('id, code, name').eq('is_active', true);
  return (rows as List).cast<Map<String, dynamic>>();
});

/// Verifikasi anggota via RPC transaksional (hanya pengurus berwenang).
Future<void> verifikasiAnggota({
  required String userId,
  required String nomorAnggota,
  required String? kridaId,
}) async {
  await SupabaseService.client.rpc('rpc_verify_member', params: {
    'p_user_id': userId,
    'p_nomor_anggota': nomorAnggota,
    'p_krida_id': kridaId,
  });
}

/// Daftar seluruh anggota (untuk panel admin).
Future<List<Map<String, dynamic>>> daftarAnggota() async {
  final rows = await SupabaseService.client
      .from('profiles')
      .select('id, nomor_anggota, full_name, status, role, krida:krida_id(code)')
      .order('created_at', ascending: false)
      .limit(100);
  return (rows as List).map((r) => {
    'id': r['id'],
    'nomor': r['nomor_anggota'] ?? '-',
    'nama': r['full_name'],
    'status': r['status'],
    'role': r['role'],
    'krida': (r['krida'] as Map<String, dynamic>?)?['code'] ?? '-',
  } as Map<String, dynamic>).toList();
}
