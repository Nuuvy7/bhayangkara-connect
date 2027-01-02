import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/app_config.dart';
import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/main_shell.dart';

/// Titik masuk Bhayangkara Connect.
/// Kredensial Supabase dibaca dari --dart-define (lihat env.example).
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.init();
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
      // Jika Supabase belum dikonfigurasi, tetap tampilkan UI mode uji.
      home: (!AppConfig.isSupabaseConfigured ||
              auth.stage == AuthStage.belumLogin)
          ? const LoginScreen()
          : const MainShell(),
    );
  }
}
