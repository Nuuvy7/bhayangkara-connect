/// Konfigurasi aplikasi terpusat.
/// Nilai Supabase diambil dari --dart-define agar tidak di-commit
/// (lihat AGENTS.md bagian Environment Variables).
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Selama backend belum diintegrasikan, UI berjalan dengan data mock.
  static const bool useMockData = true;

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
