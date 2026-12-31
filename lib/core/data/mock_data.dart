/// Data contoh (mock) untuk pengembangan UI.
/// Seluruh data ini akan digantikan Supabase saat integrasi backend.
/// Hari & tanggal disesuaikan dengan kalender tahun 2026 agar demo konsisten.
class MockData {
  static const profil = {
    'nama': 'Rizky Pratama',
    'nomor': 'SB-KBY-2026-0142',
    'krida': 'Krida Lalu Lintas (LANTAS)',
    'pangkalan': 'SMA Negeri 3 Jakarta',
    'jabatan': 'Anggota',
    'status': 'Aktif',
    'poin': 340,
    'token_kartu': 'a3f81c92e7d54b06f9123456789abcdef0123456',
  };

  static final pengumuman = [
    {
      'judul': 'Latihan Rutin Mingguan',
      'isi': 'Latihan rutin dilaksanakan Sabtu pukul 16.00 di Lapangan Pangkalan. Wajib membawa seragam lengkap.',
      'tanggal': '10 Mei 2026',
    },
    {
      'judul': 'Pendaftaran Jambore Ranting Dibuka',
      'isi': 'Kuota 40 anggota. Daftarkan dirimu melalui menu Kegiatan sebelum 20 Mei 2026.',
      'tanggal': '8 Mei 2026',
    },
  ];

  /// Kegiatan. Catatan:
  /// - [max] = kuota peserta, [peserta] = jumlah terdaftar
  /// - [pengurus] = hanya untuk pengurus (rapat dewan, dsb.)
  /// - [terdaftarSaya] = status pendaftaran akun demo
  /// - [catatan] = keterangan dispensasi/izin (kegiatan jam sekolah/malam)
  static final kegiatan = [
    {
      'judul': 'Latihan Rutin #12',
      'tipe': 'Latihan Rutin',
      'tanggal': 'Sabtu, 16 Mei 2026',
      'jam': '16.00 - 18.00',
      'lokasi': 'Lapangan Pangkalan',
      'peserta': 28,
      'max': 40,
      'poin': 10,
      'pengurus': false,
      'terdaftarSaya': true,
      'status': 'Terjadwal',
      'tanggal_dt': DateTime(2026, 5, 16),
    },
    {
      'judul': 'Pendaftaran Jambore Ranting 2026',
      'tipe': 'Acara Khusus',
      'tanggal': 'Minggu, 14 Juni 2026',
      'jam': '07.00 - 16.00',
      'lokasi': 'Camp Ground Ranting Kebayoran Baru',
      'peserta': 12,
      'max': 40,
      'poin': 25,
      'pengurus': false,
      'terdaftarSaya': false,
      'status': 'Terjadwal',
      'tanggal_dt': DateTime(2026, 6, 14),
    },
    {
      'judul': 'Sosialisasi K3 Lalu Lintas',
      'tipe': 'Sosialisasi',
      'tanggal': 'Senin, 25 Mei 2026',
      'jam': '09.00 - 12.00',
      'lokasi': 'Aula SMA Negeri 3 Jakarta',
      'peserta': 15,
      'max': 30,
      'poin': 15,
      'pengurus': false,
      'terdaftarSaya': false,
      'status': 'Terjadwal',
      'catatan': 'Kegiatan berlangsung pada jam sekolah. Ajukan dispensasi '
          'atau izin keterangan sekolah melalui Dewan Saka sebelum hari-H.',
      'tanggal_dt': DateTime(2026, 5, 25),
    },
    {
      'judul': 'Rapat Koordinasi Pengurus',
      'tipe': 'Rapat',
      'tanggal': 'Sabtu, 30 Mei 2026',
      'jam': '19.00 - 20.30',
      'lokasi': 'Markas Ranting Kebayoran Baru',
      'peserta': 12,
      'max': 15,
      'poin': 10,
      'pengurus': true,
      'terdaftarSaya': false,
      'status': 'Terjadwal',
      'catatan': 'Kegiatan malam hari. Anggota pelajar diharapkan mendapat '
          'izin orang tua/wali; tersedia surat dispensasi dari ranting.',
      'tanggal_dt': DateTime(2026, 5, 30),
    },
  ];

  static final anggota = [
    {'nama': 'Rizky Pratama', 'nomor': 'SB-KBY-2026-0142', 'krida': 'LANTAS', 'status': 'Aktif'},
    {'nama': 'Dewi Anggraini', 'nomor': 'SB-KBY-2026-0107', 'krida': 'TIBMAS', 'status': 'Aktif'},
    {'nama': 'Fajar Nugroho', 'nomor': 'SB-KBY-2026-0119', 'krida': 'P2B', 'status': 'Pending'},
    {'nama': 'Salsabila Putri', 'nomor': 'SB-KBY-2026-0131', 'krida': 'LANTAS', 'status': 'Aktif'},
    {'nama': 'Andi Saputra', 'nomor': 'SB-KBY-2026-0155', 'krida': 'TPTKP', 'status': 'Pending'},
    {'nama': 'Nadia Rahma', 'nomor': 'SB-KBY-2025-0033', 'krida': 'TIBMAS', 'status': 'Aktif'},
  ];

  /// Materi Akademi. [durasi] & [ukuran] membantu anggota pelajar
  /// memperhitungkan waktu & kuota internet.
  static final modul = [
    {
      'judul': 'Dasar-Dasar Kepramukaan',
      'kategori': 'Kepramukaan (Umum)',
      'format': 'PDF',
      'progres': 0.8,
      'poin': 15,
      'durasi': '± 15 mnt baca',
      'ukuran': '2,4 MB',
    },
    {
      'judul': 'Tata Tertib Lalu Lintas Dasar',
      'kategori': 'LANTAS — Lalu Lintas',
      'format': 'Artikel',
      'progres': 0.4,
      'poin': 15,
      'durasi': '± 8 mnt baca',
      'ukuran': 'online',
    },
    {
      'judul': 'Pertolongan Pertama di TKP',
      'kategori': 'TPTKP — TKP Perkara',
      'format': 'Video',
      'progres': 0.0,
      'poin': 20,
      'durasi': '± 12 mnt tonton',
      'ukuran': 'streaming',
    },
    {
      'judul': 'Kesiapsiagaan Bencana Gempa',
      'kategori': 'P2B — Penanggulangan Bencana',
      'format': 'PDF',
      'progres': 0.0,
      'poin': 20,
      'durasi': '± 18 mnt baca',
      'ukuran': '3,1 MB',
    },
    {
      'judul': 'Pengamanan Lingkungan Dasar',
      'kategori': 'TIBMAS — Ketertiban Masyarakat',
      'format': 'Artikel',
      'progres': 0.0,
      'poin': 10,
      'durasi': '± 6 mnt baca',
      'ukuran': 'online',
    },
  ];

  static final album = [
    {'judul': 'Latihan Rutin #11', 'jumlah': 24, 'kategori': 'Kegiatan'},
    {'judul': 'Sosialisasi Antinarkoba', 'jumlah': 18, 'kategori': 'Kegiatan'},
    {'judul': 'Upacara Peringatan', 'jumlah': 12, 'kategori': 'Seremonial'},
    {'judul': 'Pelatihan P3K', 'jumlah': 9, 'kategori': 'Pelatihan'},
  ];

  static final arsip = [
    {'judul': 'Surat Permohonan Izin Lapangan', 'kategori': 'Surat Keluar', 'visibilitas': 'Pengurus', 'tanggal': '02 Mei 2026'},
    {'judul': 'Proposal Jambore Ranting 2026', 'kategori': 'Proposal', 'visibilitas': 'Pengurus', 'tanggal': '28 Apr 2026'},
    {'judul': 'LPJ Latihan Rutin #10', 'kategori': 'LPJ', 'visibilitas': 'Pengurus', 'tanggal': '26 Apr 2026'},
    {'judul': 'Jadwal Latihan Semester II', 'kategori': 'Dokumentasi', 'visibilitas': 'Semua Anggota', 'tanggal': '20 Apr 2026'},
    {'judul': 'Notulen Rapat Pengurus April', 'kategori': 'Notulen', 'visibilitas': 'Pengurus', 'tanggal': '15 Apr 2026'},
  ];

  static final aspirasi = [
    {'judul': 'Usulan tambahan sesi belajar kuis', 'kategori': 'Usulan Proker', 'status': 'Diproses', 'tanggal': '9 Mei 2026', 'balasan': 'Akan dibahas di rapat pengurus berikutnya.'},
    {'judul': 'Evaluasi kegiatan bakti sosial', 'kategori': 'Evaluasi Kegiatan', 'status': 'Ditinjau', 'tanggal': '5 Mei 2026', 'balasan': ''},
    {'judul': 'Perbaikan jadwal yang bentrok', 'kategori': 'Kritik & Saran', 'status': 'Selesai', 'tanggal': '27 Apr 2026', 'balasan': 'Jadwal sudah diperbarui, terima kasih.'},
  ];

  static final transaksiPoin = [
    {'keterangan': 'Presensi QR — Latihan Rutin #11', 'poin': 10, 'tanggal': '10 Mei 2026'},
    {'keterangan': 'Lulus kuis: Dasar-Dasar Kepramukaan', 'poin': 15, 'tanggal': '8 Mei 2026'},
    {'keterangan': 'Kontribusi kepanitiaan bakti sosial', 'poin': 25, 'tanggal': '3 Mei 2026'},
    {'keterangan': 'Presensi QR — Pelatihan P3K', 'poin': 10, 'tanggal': '1 Mei 2026'},
  ];

  static final badges = [
    {'nama': 'Langkah Pertama', 'tercapai': true},
    {'nama': 'Pembelajar Bhayangkara', 'tercapai': true},
    {'nama': 'Disiplin Presensi', 'tercapai': false},
    {'nama': 'Teladan Kontribusi', 'tercapai': false},
  ];
}
