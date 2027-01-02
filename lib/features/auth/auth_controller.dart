import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../core/services/supabase_service.dart';

/// Status sesi pengguna.
/// - terautentikasi: login Supabase sukses (profil sudah dibuat otomatis
///   oleh trigger handle_new_user dengan status pending_verification).
/// - menungguVerifikasi: akun login tapi belum diverifikasi pengurus.
enum AuthStage { belumLogin, menungguVerifikasi, terautentikasi }

class AuthState {
  final AuthStage stage;
  final String? email;
  final String? error;
  final bool loading;
  const AuthState({
    required this.stage,
    this.email,
    this.error,
    this.loading = false,
  });
}

/// Controller autentikasi — Supabase Auth asli; fallback mock hanya
/// ketika kredensial belum diisi (mode uji UI).
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    // "Remember me": Supabase memulihkan sesi tersimpan secara otomatis.
    // Jika masih ada sesi valid, langsung masuk tanpa login ulang.
    if (AppConfig.isSupabaseConfigured &&
        SupabaseService.client.auth.currentSession != null &&
        SupabaseService.client.auth.currentUser != null) {
      return AuthState(
        stage: AuthStage.terautentikasi,
        email: SupabaseService.client.auth.currentUser?.email,
      );
    }
    return const AuthState(stage: AuthStage.belumLogin);
  }

  /// Login email + kata sandi (supabase.auth.signInWithPassword).
  Future<void> login(String email, String password) async {
    state = const AuthState(stage: AuthStage.belumLogin, loading: true);
    try {
      if (!AppConfig.isSupabaseConfigured) {
        // Mode uji UI tanpa backend.
        await Future.delayed(const Duration(milliseconds: 400));
        state = AuthState(stage: AuthStage.terautentikasi, email: email);
        return;
      }
      final res = await SupabaseService.client.auth
          .signInWithPassword(email: email, password: password);
      final uid = res.user?.id;
      if (uid == null) throw Exception('Login gagal, coba lagi.');
      state = AuthState(stage: AuthStage.terautentikasi, email: email);
      // TODO(backend fase 2): cek kolom status profil untuk menentukan
      // menungguVerifikasi vs terautentikasi (query profiles via RLS).
    } on Exception catch (e) {
      // Pesan ramah pengguna dalam Bahasa Indonesia.
      String pesan = 'Login gagal. Periksa email dan kata sandi.';
      final s = e.toString();
      if (s.contains('Invalid login')) {
        pesan = 'Email atau kata sandi salah.';
      } else if (s.contains('Email not confirmed')) {
        pesan = 'Email belum dikonfirmasi. Cek kotak masuk Anda.';
      }
      state = AuthState(stage: AuthStage.belumLogin, error: pesan);
    }
  }

  /// Pendaftaran anggota baru — trigger handle_new_user otomatis membuat
  /// profil berstatus pending_verification (anti privilege escalation).
  Future<void> register(
      String nama, String email, String phone, String pangkalan) async {
    state = const AuthState(stage: AuthStage.belumLogin, loading: true);
    try {
      if (!AppConfig.isSupabaseConfigured) {
        await Future.delayed(const Duration(milliseconds: 400));
        state = AuthState(stage: AuthStage.terautentikasi, email: email);
        return;
      }
      await SupabaseService.client.auth.signUp(
        email: email,
        password: _sandiSementara,
        data: {'full_name': nama, 'phone': phone, 'pangkalan': pangkalan},
      );
      // Pendaftaran berhasil: tunggu verifikasi pengurus / konfirmasi email.
      state = AuthState(
          stage: AuthStage.menungguVerifikasi,
          email: email,
          error: null);
    } on Exception {
      state = const AuthState(
        stage: AuthStage.belumLogin,
        error: 'Pendaftaran gagal. Email mungkin sudah terdaftar.',
      );
    }
  }

  void logout() {
    if (AppConfig.isSupabaseConfigured) {
      SupabaseService.client.auth.signOut();
    }
    state = const AuthState(stage: AuthStage.belumLogin);
  }

  // Kata sandi sementara — TODO: formulir pendaftaran meminta sandi sendiri.
  static const _sandiSementara = 'saka-bhayangkara-temp-2026';
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
