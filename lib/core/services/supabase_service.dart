import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

/// Wrapper inisialisasi Supabase — dipanggil sekali di main().
class SupabaseService {
  static Future<void> init() async {
    if (!AppConfig.isSupabaseConfigured) {
      // Jalankan tanpa kredensial (mis. hanya untuk uji UI): jangan crash.
      return;
    }
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  /// Profil anggota yang sedang login (tabel public.profiles).
  static String? get currentUserId => client.auth.currentUser?.id;
}
