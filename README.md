# Bhayangkara Connect

Aplikasi mobile Android untuk **Saka Bhayangkara Ranting Kebayoran Baru** — digitalisasi keanggotaan, presensi QR, kegiatan, E-Learning (Akademi Bhayangkara), E-Arsip, aspirasi anggota, dan Saka Point.

## Fitur

- Autentikasi anggota (login & pendaftaran dengan verifikasi pengurus)
- Kartu Anggota Digital dengan QR identitas
- Presensi QR Code dinamis + pengajuan izin/sakit + rekap kehadiran
- Informasi kegiatan & jadwal latihan
- Akademi Bhayangkara — materi & kuis pilihan ganda
- Dokumentasi galeri kegiatan & E-Arsip dokumen organisasi
- Aspirasi anggota dengan pelacakan tindak lanjut
- Saka Point, riwayat transaksi poin & badge pencapaian

## Teknologi

| Bagian     | Teknologi                                 |
| ---------- | ----------------------------------------- |
| Aplikasi   | Flutter (Material 3) + Riverpod           |
| Backend    | Supabase (PostgreSQL, Auth, Storage, RPC) |
| Notifikasi | Firebase Cloud Messaging                  |

Tema: **Navy Blue** `#0A192F` / `#102A43` — **White** — **Gold** `#D4AF37`.

## Build dari sumber

```bash
flutter pub get
flutter build apk --release   # atau --debug
```

Hasil build ada di `build/app/outputs/flutter-apk/`.

## Unduh

APK debug terbaru tersedia di tab [**Releases**](../../releases).

## Status Pengembangan

- [x] Rancangan UI Fase 1 (MVP) — seluruh modul tampilan
- [ ] Integrasi backend Supabase (autentikasi, database, storage)
- [ ] Presensi QR asli (kamera) & push notification
- [ ] Ekspor laporan PDF/Excel

## Lisensi

Hak cipta © Saka Bhayangkara Ranting Kebayoran Baru.
