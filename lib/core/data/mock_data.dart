/// Data contoh (mock) untuk pengembangan UI.
/// Seluruh data ini akan digantikan Supabase saat integrasi backend.
class MockData {
  static const profil = {
    'nama': 'Rizky Pratama',
    'nomor': 'SB-KBY-2026-0142',
    'krida': 'Krida Lalu Lintas',
    'pangkalan': 'SMA Negeri 3 Jakarta',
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

  static final kegiatan = [
    {
      'judul': 'Latihan Rutin #12',
      'tipe': 'Latihan Rutin',
      'tanggal': 'Sabtu, 17 Mei 2026',
      'jam': '16.00 - 18.00',
      'lokasi': 'Lapangan Pangkalan',
      'peserta': 28,
      'status': 'Terjadwal',
      'tanggal_dt': DateTime(2026, 5, 17),
    },
    {
      'judul': 'Sosialisasi K3 Lalu Lintas',
      'tipe': 'Sosialisasi',
      'tanggal': 'Minggu, 25 Mei 2026',
      'jam': '09.00 - 12.00',
      'lokasi': 'Aula SMA Negeri 3 Jakarta',
      'peserta': 15,
      'status': 'Terjadwal',
      'tanggal_dt': DateTime(2026, 5, 25),
    },
    {
      'judul': 'Rapat Koordinasi Pengurus',
      'tipe': 'Rapat',
      'tanggal': 'Jumat, 30 Mei 2026',
      'jam': '19.00 - 20.30',
      'lokasi': 'Markas Ranting Kebayoran Baru',
      'peserta': 12,
      'status': 'Terjadwal',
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

  static final modul = [
    {'judul': 'Dasar-Dasar Kepramukaan', 'kategori': 'Kepramukaan', 'format': 'PDF', 'progres': 0.8, 'poin': 15},
    {'judul': 'Tata Tertib Lalu Lintas Dasar', 'kategori': 'LANTAS', 'format': 'Artikel', 'progres': 0.4, 'poin': 15},
    {'judul': 'Pertolongan Pertama Kecelakaan', 'kategori': 'TPTKP', 'format': 'Video', 'progres': 0.0, 'poin': 20},
    {'judul': 'Kesiapsiagaan Bencana Gempa', 'kategori': 'P2B', 'format': 'PDF', 'progres': 0.0, 'poin': 20},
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
