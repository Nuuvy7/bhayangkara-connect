import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';

/// Status sesi pengguna. Saat backend aktif, state ini diambil dari
/// Supabase Auth + kolom status di tabel profiles.
enum AuthStage { belumLogin, menungguVerifikasi, terautentikasi }

class AuthState {
  final AuthStage stage;
  final String? email;
  const AuthState({required this.stage, this.email});
}

/// Controller autentikasi (mock): login apa pun diterima dan
/// langsung dianggap terverifikasi agar seluruh UI bisa diuji.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState(stage: AuthStage.belumLogin);

  void login(String email, String password) {
    // TODO(backend): ganti dengan supabase.auth.signInWithPassword().
    assert(AppConfig.useMockData, 'Login mock hanya untuk mode UI.');
    state = AuthState(
      stage: AuthStage.terautentikasi,
      email: email,
    );
  }

  void register(String nama, String email, String phone, String pangkalan) {
    // TODO(backend): supabase.auth.signUp() + trigger handle_new_user()
    // akan membuat profil dengan status pending_verification.
    state = AuthState(
      stage: AuthStage.terautentikasi,
      email: email,
    );
  }

  void logout() => state = const AuthState(stage: AuthStage.belumLogin);
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
