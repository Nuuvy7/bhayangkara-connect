/// Konfigurasi aplikasi terpusat.
/// Kredensial Supabase HANYA lewat --dart-define / --dart-define-from-file=.env
/// agar tidak pernah tersimpan di dalam kode yang di-commit (AGENTS.md §4.3).
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Selama migrasi backend, sebagian UI masih memakai data mock.
  static const bool useMockData = false;

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
