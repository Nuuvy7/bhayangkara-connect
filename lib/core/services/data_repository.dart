import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../utils/formatters.dart';
import '../data/mock_data.dart';
import 'supabase_service.dart';

/// Repository data: mengambil data asli dari Supabase.
/// Jika Supabase belum dikonfigurasi / gagal, otomatis jatuh ke data mock.

const _peranPengurus = ['super_admin', 'pamong', 'dewan_saka', 'pemimpin_krida'];

bool apakahPengurus(Map<String, dynamic>? profil) =>
    _peranPengurus.contains(profil?['role']);

bool get isBackend => AppConfig.isSupabaseConfigured && SupabaseService.currentUserId != null;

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
    'id': res['id'],
    'nama': res['full_name'] ?? 'Anggota',
    'nomor': res['nomor_anggota'] ?? 'Belum diterbitkan',
    'krida': k != null ? k['name'] : 'Belum ditentukan',
    'pangkalan': p != null ? p['name'] : 'Belum diisi',
    'status': (res['status'] == 'aktif')
        ? 'Aktif'
        : (res['status'] == 'pending_verification' ? 'Menunggu Verifikasi' : 'Nonaktif'),
    'role': res['role'],
    'token_kartu': res['digital_card_token'] ?? '',
  };
}

final profilSayaProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  if (!isBackend) return MockData.profil;
  try {
    return await _ambilProfilSaya();
  } catch (_) {
    return MockData.profil;
  }
});

// ---------- Pengumuman ----------
final pengumumanProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.pengumuman;
  try {
    final rows = await SupabaseService.client
        .from('announcements')
        .select('id, title, body, published_at')
        .order('published_at', ascending: false)
        .limit(10);
    final list = (rows as List).map((r) => {
      'id': r['id'],
      'judul': r['title'],
      'isi': r['body'],
      'tanggal': Formatters.tanggal(DateTime.parse(r['published_at']).toLocal()),
    }).toList();
    return list.isEmpty ? MockData.pengumuman : list.cast<Map<String, dynamic>>();
  } catch (_) {
    return MockData.pengumuman;
  }
});

// ---------- Kegiatan ----------
final kegiatanProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.kegiatan;
  try {
    final rows = await SupabaseService.client
        .from('events')
        .select('id, title, description, event_type, status, start_at, end_at, location_name, points_reward, max_participants')
        .neq('status', 'draft')
        .order('start_at', ascending: true)
        .limit(30);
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
      final statusLabel = switch (r['status']) {
        'terjadwal' => 'Terjadwal',
        'berlangsung' => 'Berlangsung',
        'selesai' => 'Selesai',
        'dibatalkan' => 'Dibatalkan',
        _ => r['status'],
      };
      return {
        'id': r['id'],
        'judul': r['title'],
        'deskripsi': r['description'] ?? '',
        'tipe': tipeLabel,
        'tipe_raw': tipe,
        'tanggal': '${Formatters.hari(mulai)}, ${Formatters.tanggal(mulai)}',
        'jam': '${mulai.hour.toString().padLeft(2, '0')}.${mulai.minute.toString().padLeft(2, '0')} - '
            '${selesai.hour.toString().padLeft(2, '0')}.${selesai.minute.toString().padLeft(2, '0')}',
        'lokasi': r['location_name'] ?? '-',
        'poin': r['points_reward'] ?? 10,
        'max': r['max_participants'] ?? 40,
        'status': statusLabel,
        'tanggal_dt': mulai,
      } as Map<String, dynamic>;
    }).toList();
    return list.isEmpty ? MockData.kegiatan : list;
  } catch (_) {
    return MockData.kegiatan;
  }
});

// ---------- Statistik keaktifan saya ----------
final statistikProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  if (!isBackend) {
    return {'kehadiran': '92%', 'poin': 340, 'badge': 2, 'streak': '4x'};
  }
  try {
    final uid = SupabaseService.currentUserId!;
    final poin = await SupabaseService.client
        .from('point_transactions')
        .select('points')
        .eq('user_id', uid);
    final totalPoin = (poin as List).fold<int>(0, (t, r) => t + (r['points'] as int));
    final hadir = await SupabaseService.client
        .from('attendance_records')
        .select('status')
        .eq('user_id', uid);
    final hadirCount = (hadir as List).where((r) => r['status'] == 'hadir').length;
    final badges = await SupabaseService.client
        .from('member_badges')
        .select('id')
        .eq('user_id', uid);
    return {
      'kehadiran': hadir.isEmpty
          ? '-'
          : '${(hadirCount * 100 / hadir.length).round()}%',
      'poin': totalPoin,
      'badge': badges.length,
      'streak': hadirCount > 0 ? '${hadirCount}x' : '-',
    };
  } catch (_) {
    return {'kehadiran': '-', 'poin': 0, 'badge': 0, 'streak': '-'};
  }
});

// ---------- Riwayat poin & badge ----------
final riwayatPoinProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.transaksiPoin;
  try {
    final rows = await SupabaseService.client
        .from('point_transactions')
        .select('points, description, created_at')
        .order('created_at', ascending: false)
        .limit(30);
    return (rows as List).map((r) => {
      'keterangan': r['description'],
      'poin': r['points'],
      'tanggal': Formatters.tanggal(DateTime.parse(r['created_at']).toLocal()),
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.transaksiPoin;
  }
});

final badgeSayaProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.badges;
  try {
    final semua = await SupabaseService.client.from('badges').select('id, name');
    final milikku = await SupabaseService.client
        .from('member_badges')
        .select('badge_id')
        .eq('user_id', SupabaseService.currentUserId!);
    final idsMilikku = (milikku as List).map((m) => m['badge_id']).toSet();
    return (semua as List).map((b) => {
      'nama': b['name'],
      'tercapai': idsMilikku.contains(b['id']),
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.badges;
  }
});

// ---------- Rekap kehadiran saya ----------
final rekapKehadiranProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return [
    {'kegiatan': 'Latihan Rutin #11', 'tanggal': '10 Mei 2026', 'status': 'hadir'},
  ];
  try {
    final rows = await SupabaseService.client
        .from('attendance_records')
        .select('status, events(title, start_at)')
        .eq('user_id', SupabaseService.currentUserId!)
        .order('checked_in_at', ascending: false)
        .limit(30);
    return (rows as List).map((r) {
      final ev = r['events'] as Map<String, dynamic>?;
      return {
        'kegiatan': ev?['title'] ?? '-',
        'tanggal': ev?['start_at'] != null
            ? Formatters.tanggal(DateTime.parse(ev!['start_at']).toLocal())
            : '-',
        'status': r['status'],
      } as Map<String, dynamic>;
    }).toList();
  } catch (_) {
    return [];
  }
});

// ---------- Akademi: modul ----------
final modulProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.modul;
  try {
    final rows = await SupabaseService.client
        .from('learning_modules')
        .select('id, title, category, format, description, content_body, external_url, file_path, points_reward, order_index, duration_minutes')
        .eq('is_published', true)
        .order('order_index', ascending: true);
    final progres = await SupabaseService.client
        .from('learning_progress')
        .select('module_id, progress_percent')
        .eq('user_id', SupabaseService.currentUserId!);
    final pMap = <String, int>{
      for (final p in progres as List) p['module_id'] as String: p['progress_percent'] as int,
    };
    return (rows as List).map((r) {
      final pct = (pMap[r['id']] ?? 0) as int;
      return {
        'id': r['id'],
        'judul': r['title'],
        'kategori': r['category'],
        'format': (r['format'] as String).toUpperCase(),
        'deskripsi': r['description'] ?? '',
        'konten': r['content_body'] ?? '',
        'url': r['external_url'],
        'poin': r['points_reward'],
        'progres': pct / 100.0,
        'durasi': r['duration_minutes'] != null ? '±${r['duration_minutes']} mnt' : '—',
        'ukuran': r['file_path'] != null ? 'PDF' : 'online',
      } as Map<String, dynamic>;
    }).toList();
  } catch (_) {
    return MockData.modul;
  }
});

// ---------- E-Arsip & galeri ----------
final arsipProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.arsip;
  try {
    final rows = await SupabaseService.client
        .from('archives')
        .select('id, title, category, document_date, visibility')
        .order('document_date', ascending: false)
        .limit(50);
    return (rows as List).map((r) => {
      'id': r['id'],
      'judul': r['title'],
      'kategori': (r['category'] as String).replaceAll('_', ' '),
      'visibilitas': r['visibility'] == 'publik_anggota' ? 'Semua Anggota' : 'Pengurus',
      'tanggal': Formatters.tanggal(DateTime.parse(r['document_date'])),
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.arsip;
  }
});

final albumProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.album;
  try {
    final rows = await SupabaseService.client
        .from('media_albums')
        .select('id, title, category, media_items(count)')
        .order('created_at', ascending: false)
        .limit(20);
    return (rows as List).map((r) => {
      'id': r['id'],
      'judul': r['title'],
      'kategori': r['category'],
      'jumlah': ((r['media_items'] as List?)?.firstOrNull?['count']) ?? 0,
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.album;
  }
});

// ---------- Aspirasi ----------
final aspirasiProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.aspirasi;
  try {
    final rows = await SupabaseService.client
        .from('aspirations')
        .select('id, title, category, status, resolution_note, created_at')
        .order('created_at', ascending: false)
        .limit(30);
    return (rows as List).map((r) => {
      'id': r['id'],
      'judul': r['title'],
      'kategori': (r['category'] as String).replaceAll('_', ' '),
      'status': (r['status'] as String).replaceAll('_', ' '),
      'tanggal': Formatters.tanggal(DateTime.parse(r['created_at']).toLocal()),
      'balasan': r['resolution_note'] ?? '',
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.aspirasi;
  }
});

// ---------- Direktori anggota (untuk teman) ----------
final temanProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.anggota;
  try {
    final rows = await SupabaseService.client
        .from('profiles')
        .select('id, full_name, krida:krida_id(code), status')
        .eq('status', 'aktif')
        .order('full_name')
        .limit(100);
    return (rows as List).map((r) => {
      'id': r['id'],
      'nama': r['full_name'],
      'krida': (r['krida'] as Map<String, dynamic>?)?['code'] ?? '-',
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.anggota;
  }
});

// ---------- Admin ----------
final anggotaPendingProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return [];
  try {
    final rows = await SupabaseService.client
        .from('profiles')
        .select('id, full_name, email, phone, status, krida:krida_id(code)')
        .eq('status', 'pending_verification')
        .order('created_at', ascending: true);
    return (rows as List).map((r) => {
      'id': r['id'],
      'nama': r['full_name'],
      'email': r['email'],
      'krida': (r['krida'] as Map<String, dynamic>?)?['code'] ?? '-',
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return [];
  }
});

final daftarKridaProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return [];
  try {
    final rows = await SupabaseService.client.from('krida').select('id, code, name').eq('is_active', true);
    return (rows as List).cast<Map<String, dynamic>>();
  } catch (_) {
    return [];
  }
});

final daftarAnggotaProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return MockData.anggota;
  try {
    final rows = await SupabaseService.client
        .from('profiles')
        .select('id, nomor_anggota, full_name, status, role, krida:krida_id(code)')
        .order('created_at', ascending: false)
        .limit(200);
    return (rows as List).map((r) => {
      'id': r['id'],
      'nomor': r['nomor_anggota'] ?? '-',
      'nama': r['full_name'],
      'status': r['status'],
      'role': r['role'],
      'krida': (r['krida'] as Map<String, dynamic>?)?['code'] ?? '-',
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return MockData.anggota;
  }
});

final izinMasukProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return [];
  try {
    final rows = await SupabaseService.client
        .from('leave_requests')
        .select('id, reason_type, reason_text, status, created_at, profiles(full_name), events(title)')
        .order('created_at', ascending: false)
        .limit(30);
    return (rows as List).map((r) => {
      'id': r['id'],
      'nama': (r['profiles'] as Map<String, dynamic>?)?['full_name'] ?? '-',
      'kegiatan': (r['events'] as Map<String, dynamic>?)?['title'] ?? '-',
      'jenis': r['reason_type'],
      'alasan': r['reason_text'],
      'status': r['status'],
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return [];
  }
});

final auditLogProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  if (!isBackend) return [];
  try {
    final rows = await SupabaseService.client
        .from('audit_logs')
        .select('action, table_name, record_id, actor_role, created_at')
        .order('created_at', ascending: false)
        .limit(50);
    return (rows as List).map((r) => {
      'aksi': r['action'],
      'tabel': r['table_name'],
      'record': r['record_id'] ?? '-',
      'oleh': r['actor_role'] ?? '-',
      'waktu': DateTime.parse(r['created_at']).toLocal().toString().substring(0, 16),
    } as Map<String, dynamic>).toList();
  } catch (_) {
    return [];
  }
});

// ---------- Aksi tulis (via RPC / insert terproteksi) ----------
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

Future<void> kirimAspirasi({
  required String kategori,
  required String judul,
  required String isi,
  required bool anonim,
}) async {
  await SupabaseService.client.from('aspirations').insert({
    'category': kategori,
    'title': judul,
    'content': isi,
    'is_anonymous': anonim,
  });
}

Future<void> ajukanIzin({
  required String eventId,
  required String jenis,
  required String alasan,
  String? lampiranPath,
}) async {
  await SupabaseService.client.from('leave_requests').insert({
    'event_id': eventId,
    'reason_type': jenis,
    'reason_text': alasan,
    'attachment_path': lampiranPath,
  });
}

Future<void> reviewIzin(String requestId, String keputusan, {String? catatan}) async {
  await SupabaseService.client.rpc('rpc_review_leave_request', params: {
    'p_request_id': requestId,
    'p_decision': keputusan,
    'p_review_note': catatan,
  });
}

Future<void> beriPoin({
  required String userId,
  required int poin,
  required String keterangan,
}) async {
  await SupabaseService.client.rpc('rpc_award_points', params: {
    'p_user_id': userId,
    'p_points': poin,
    'p_description': keterangan,
  });
}

Future<void> beriBadge({required String userId, required String badgeId}) async {
  await SupabaseService.client.from('member_badges').insert({
    'user_id': userId,
    'badge_id': badgeId,
    'awarded_by': SupabaseService.currentUserId,
  });
}

Future<void> kirimPengumuman({
  required String judul,
  required String isi,
  bool pin = false,
}) async {
  await SupabaseService.client.from('announcements').insert({
    'title': judul,
    'body': isi,
    'is_pinned': pin,
    'created_by': SupabaseService.currentUserId,
  });
}

Future<void> buatModul({
  required String judul,
  required String kategori,
  required String format,
  required String deskripsi,
  required String konten,
  int poin = 10,
}) async {
  await SupabaseService.client.from('learning_modules').insert({
    'title': judul,
    'slug': 'modul-${DateTime.now().millisecondsSinceEpoch}',
    'description': deskripsi,
    'category': kategori,
    'format': format,
    'content_body': konten,
    'points_reward': poin,
    'is_published': true,
    'created_by': SupabaseService.currentUserId,
  });
}

Future<void> unggahArsip({
  required String judul,
  required String kategori,
  required String filePath,
  required String visibilitas,
  String? mimeType,
  int? ukuran,
}) async {
  await SupabaseService.client.from('archives').insert({
    'title': judul,
    'category': kategori,
    'file_path': filePath,
    'visibility': visibilitas,
    'mime_type': mimeType,
    'file_size_bytes': ukuran,
    'uploaded_by': SupabaseService.currentUserId,
  });
}

Future<void> prosesAspirasi(String id, String status, String catatan) async {
  await SupabaseService.client.from('aspirations').update({
    'status': status,
    'resolution_note': catatan,
    'resolved_at': DateTime.now().toUtc().toIso8601String(),
  }).eq('id', id);
}

Future<void> daftarKegiatan(String eventId) async {
  await SupabaseService.client.from('event_registrations').insert({
    'event_id': eventId,
    'user_id': SupabaseService.currentUserId,
  });
}
