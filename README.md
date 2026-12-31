# Bhayangkara Connect

Aplikasi mobile Android untuk **Saka Bhayangkara Ranting Kebayoran Baru** — digitalisasi keanggotaan, presensi QR, kegiatan, E-Learning (Akademi Bhayangkara), E-Arsip, aspirasi, dan Saka Point.

## Tech Stack
- **Flutter** (Material 3, tema Navy `#0A192F`/`#102A43` — White — Gold `#D4AF37`)
- **Supabase** (PostgreSQL, Auth, Storage, RPC transaksional)
- **Firebase Cloud Messaging** (push notification)

## Struktur
```
docs/                    BRD, PRD, SRS
AGENTS.md                Panduan wajib AI coding agent
supabase/migrations/     Migrasi SQL (skema + RLS + RPC + storage + seed)
lib/                     Kode Flutter (feature-first, sesuai AGENTS.md)
```

## Status
- [x] Perancangan (BRD/PRD/SRS/AGENTS.md)
- [x] Migrasi database awal (`001`)
- [ ] Setup project Flutter (Fase 1 MVP)
