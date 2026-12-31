import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'dashboard_screen.dart';
import '../events/events_screen.dart';
import '../attendance/scan_screen.dart';
import '../academy/academy_screen.dart';
import '../members/profile_screen.dart';

/// Kerangka navigasi utama: 5 tab (Beranda, Kegiatan, Scan QR, Akademi, Profil).
/// Tombol Scan dibuat menonjol (FAB tengah) karena menjadi akses utama absensi.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _halaman = [
    DashboardScreen(),
    EventsScreen(),
    ScanScreen(),
    AcademyScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _halaman),
      // Scan QR = aksi utama absensi: tetap menonjol namun ukuran proporsional.
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.navy,
        foregroundColor: AppColors.gold,
        elevation: 4,
        onPressed: () => setState(() => _index = 2),
        child: const Icon(Icons.qr_code_scanner, size: 26),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppColors.navy,
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_outlined, Icons.home, 'Beranda'),
            _navItem(1, Icons.event_outlined, Icons.event, 'Kegiatan'),
            const SizedBox(width: 48), // ruang untuk FAB scan
            _navItem(3, Icons.school_outlined, Icons.school, 'Akademi'),
            _navItem(4, Icons.person_outline, Icons.person, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int i, IconData ikon, IconData ikonAktif, String label) {
    final aktif = _index == i;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _index = i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(aktif ? ikonAktif : ikon,
                color: aktif ? AppColors.gold : Colors.white70, size: 22),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                color: aktif ? AppColors.gold : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
