import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/main_shell.dart';

/// Titik masuk Bhayangkara Connect.
/// Saat backend aktif: inisialisasi Supabase di sini
/// (Supabase.initialize(url: AppConfig.supabaseUrl, anonKey: ...)).
void main() {
  runApp(const ProviderScope(child: BhayangkaraConnectApp()));
}

class BhayangkaraConnectApp extends ConsumerWidget {
  const BhayangkaraConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    return MaterialApp(
      title: 'Bhayangkara Connect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: auth.stage == AuthStage.belumLogin
          ? const LoginScreen()
          : const MainShell(),
    );
  }
}
