import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bhayangkara_connect/main.dart';

void main() {
  testWidgets('Alur awal menampilkan halaman login', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: BhayangkaraConnectApp()),
    );
    // Judul aplikasi & tombol pendaftaran wajib tampil di layar awal.
    expect(find.text('Bhayangkara Connect'), findsWidgets);
    expect(find.text('Daftar Anggota Baru'), findsOneWidget);
  });
}
