/// Utilitas format teks (tanggal, poin) dalam Bahasa Indonesia.
class Formatters {
  static const List<String> _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  /// Contoh: "12 Mei 2026".
  static String tanggal(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  /// Contoh: "12 Mei 2026 • 16.00".
  static String tanggalJam(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year} • '
      '${d.hour.toString().padLeft(2, '0')}.${d.minute.toString().padLeft(2, '0')}';

  /// Nama bulan penuh, contoh: "Mei".
  static String bulan(DateTime d) =>
      const ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
        'Agustus', 'September', 'Oktober', 'November', 'Desember'][d.month - 1];

  /// Nama hari dalam Bahasa Indonesia.
  static String hari(DateTime d) =>
      const ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'][d.weekday - 1];
}
