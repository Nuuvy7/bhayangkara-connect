-- =============================================================================
-- BHAYANGKARA CONNECT — INITIAL SUPABASE MIGRATION SCRIPT
-- Organisasi : Saka Bhayangkara Ranting Kebayoran Baru
-- Target DB  : Supabase PostgreSQL (PostgreSQL 15+)
-- File       : 001_initial_bhayangkara_connect.sql
-- Versi      : 1.0.0
-- Deskripsi  : Skema lengkap untuk autentikasi/profil, keanggotaan, presensi QR,
--              manajemen kegiatan, Akademi Bhayangkara (E-Learning), E-Arsip,
--              aspirasi anggota, notifikasi (FCM), Saka Point & badge,
--              audit log, Row Level Security (RLS), RPC transaksional,
--              Storage buckets & policies, serta seed data awal.
-- =============================================================================

BEGIN;

-- =============================================================================
-- 1. EXTENSIONS
-- =============================================================================
-- gen_random_uuid() dan sha256() tersedia native di PostgreSQL 15+.
-- pgcrypto tetap diaktifkan di schema extensions untuk utilitas kriptografi lanjutan.
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- =============================================================================
-- 2. ENUM TYPES (Idempotent)
-- =============================================================================
DO $$
BEGIN
    CREATE TYPE public.app_role AS ENUM (
        'super_admin',
        'pamong',
        'dewan_saka',
        'pemimpin_krida',
        'anggota'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.member_status AS ENUM (
        'pending_verification',
        'aktif',
        'nonaktif',
        'alumni'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.attendance_status AS ENUM (
        'hadir',
        'izin',
        'sakit',
        'alpha'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.leave_request_status AS ENUM (
        'menunggu',
        'disetujui',
        'ditolak'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.event_type AS ENUM (
        'latihan_rutin',
        'kegiatan',
        'rapat',
        'sosialisasi',
        'pelatihan'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.event_status AS ENUM (
        'draft',
        'terjadwal',
        'berlangsung',
        'selesai',
        'dibatalkan'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.registration_status AS ENUM (
        'terdaftar',
        'dibatalkan',
        'hadir',
        'tidak_hadir'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.content_format AS ENUM (
        'pdf',
        'artikel',
        'video',
        'presentasi',
        'tautan'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.document_category AS ENUM (
        'surat_masuk',
        'surat_keluar',
        'proposal',
        'lpj',
        'notulen',
        'dokumentasi',
        'sk_organisasi',
        'lainnya'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.document_visibility AS ENUM (
        'publik_anggota',
        'pengurus',
        'terbatas_pamong'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.aspiration_category AS ENUM (
        'kritik_saran',
        'aspirasi',
        'evaluasi_kegiatan',
        'usulan_proker',
        'laporan_internal'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.aspiration_status AS ENUM (
        'terkirim',
        'ditinjau',
        'diproses',
        'selesai',
        'ditutup'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.point_source_type AS ENUM (
        'presensi',
        'kegiatan',
        'kuis',
        'kontribusi_khusus',
        'koreksi_admin'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
    CREATE TYPE public.notification_type AS ENUM (
        'pengumuman',
        'pengingat_kegiatan',
        'perubahan_jadwal',
        'pengingat_presensi',
        'status_izin',
        'akademi',
        'poin',
        'sistem'
    );
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

-- =============================================================================
-- 3. CORE TABLES
-- =============================================================================

-- 3.1 Master Pangkalan (Asal Sekolah / Gugus Depan)
CREATE TABLE IF NOT EXISTS public.pangkalan (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name             TEXT NOT NULL UNIQUE,
    address          TEXT,
    coordinator_name TEXT,
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.2 Master Krida Saka Bhayangkara
CREATE TABLE IF NOT EXISTS public.krida (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code        TEXT NOT NULL UNIQUE,
    name        TEXT NOT NULL,
    description TEXT,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.3 Profil & Keanggotaan (terhubung 1:1 ke auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id                 UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    nomor_anggota      TEXT UNIQUE,
    full_name          TEXT NOT NULL,
    email              TEXT NOT NULL,
    phone              TEXT,
    gender             TEXT CHECK (gender IN ('L', 'P')),
    birth_date         DATE,
    address            TEXT,
    avatar_path        TEXT,
    pangkalan_id       UUID REFERENCES public.pangkalan(id) ON DELETE SET NULL,
    krida_id           UUID REFERENCES public.krida(id) ON DELETE SET NULL,
    role               public.app_role NOT NULL DEFAULT 'anggota',
    status             public.member_status NOT NULL DEFAULT 'pending_verification',
    joined_at          DATE DEFAULT CURRENT_DATE,
    verified_by        UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    verified_at        TIMESTAMPTZ,
    digital_card_token TEXT UNIQUE DEFAULT replace(gen_random_uuid()::TEXT, '-', ''),
    is_active          BOOLEAN NOT NULL DEFAULT TRUE,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.4 Token Perangkat Push Notification (Firebase Cloud Messaging)
CREATE TABLE IF NOT EXISTS public.user_fcm_tokens (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    device_id   TEXT,
    fcm_token   TEXT NOT NULL UNIQUE,
    platform    TEXT NOT NULL DEFAULT 'android' CHECK (platform IN ('android', 'ios', 'web')),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.5 Pengumuman Resmi
CREATE TABLE IF NOT EXISTS public.announcements (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title           TEXT NOT NULL,
    body            TEXT NOT NULL,
    is_pinned       BOOLEAN NOT NULL DEFAULT FALSE,
    target_roles    public.app_role[], -- NULL berarti untuk semua role
    target_krida_id UUID REFERENCES public.krida(id) ON DELETE SET NULL,
    published_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    expires_at      TIMESTAMPTZ,
    created_by      UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT announcements_expiry_chk CHECK (expires_at IS NULL OR expires_at > published_at)
);

-- 3.6 Kegiatan & Jadwal Latihan Rutin
CREATE TABLE IF NOT EXISTS public.events (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title                 TEXT NOT NULL,
    description           TEXT,
    event_type            public.event_type NOT NULL DEFAULT 'latihan_rutin',
    status                public.event_status NOT NULL DEFAULT 'terjadwal',
    krida_id              UUID REFERENCES public.krida(id) ON DELETE SET NULL, -- NULL = seluruh anggota
    location_name         TEXT NOT NULL,
    location_address      TEXT,
    latitude              NUMERIC(9, 6),
    longitude             NUMERIC(9, 6),
    start_at              TIMESTAMPTZ NOT NULL,
    end_at                TIMESTAMPTZ NOT NULL,
    registration_deadline TIMESTAMPTZ,
    max_participants      INT CHECK (max_participants IS NULL OR max_participants > 0),
    check_in_open_at      TIMESTAMPTZ,
    check_in_close_at     TIMESTAMPTZ,
    points_reward         INT NOT NULL DEFAULT 10 CHECK (points_reward >= 0),
    created_by            UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT events_time_chk CHECK (end_at > start_at),
    CONSTRAINT events_checkin_chk CHECK (
        check_in_open_at IS NULL OR check_in_close_at IS NULL OR check_in_close_at >= check_in_open_at
    )
);

-- 3.7 Pendaftaran Peserta Kegiatan
CREATE TABLE IF NOT EXISTS public.event_registrations (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id      UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    user_id       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    status        public.registration_status NOT NULL DEFAULT 'terdaftar',
    registered_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (event_id, user_id)
);

-- 3.8 Sesi QR Code Dinamis untuk Presensi (Anti-Screenshot / Anti-Manipulasi)
CREATE TABLE IF NOT EXISTS public.attendance_qr_sessions (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id    UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    token_hash  TEXT NOT NULL UNIQUE, -- SHA-256 hex dari raw token
    valid_from  TIMESTAMPTZ NOT NULL DEFAULT now(),
    valid_until TIMESTAMPTZ NOT NULL,
    is_revoked  BOOLEAN NOT NULL DEFAULT FALSE,
    created_by  UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT qr_validity_chk CHECK (valid_until > valid_from)
);

-- 3.9 Rekam Kehadiran / Presensi
CREATE TABLE IF NOT EXISTS public.attendance_records (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id            UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    user_id             UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    qr_session_id       UUID REFERENCES public.attendance_qr_sessions(id) ON DELETE SET NULL,
    status              public.attendance_status NOT NULL DEFAULT 'hadir',
    checked_in_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    verification_method TEXT NOT NULL CHECK (verification_method IN ('qr', 'manual_admin', 'izin_disetujui')),
    verified_by         UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    notes               TEXT,
    created_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (event_id, user_id)
);

-- 3.10 Pengajuan Izin & Ketidakhadiran
CREATE TABLE IF NOT EXISTS public.leave_requests (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id        UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    reason_type     TEXT NOT NULL CHECK (reason_type IN ('izin', 'sakit')),
    reason_text     TEXT NOT NULL,
    attachment_path TEXT,
    status          public.leave_request_status NOT NULL DEFAULT 'menunggu',
    reviewed_by     UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    reviewed_at     TIMESTAMPTZ,
    review_note     TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (event_id, user_id)
);

-- 3.11 Akademi Bhayangkara — Modul Pembelajaran
CREATE TABLE IF NOT EXISTS public.learning_modules (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title            TEXT NOT NULL,
    slug             TEXT NOT NULL UNIQUE,
    description      TEXT,
    krida_id         UUID REFERENCES public.krida(id) ON DELETE SET NULL, -- NULL = materi umum
    category         TEXT NOT NULL DEFAULT 'kepramukaan',
    format           public.content_format NOT NULL DEFAULT 'pdf',
    content_body     TEXT,
    file_path        TEXT,
    external_url     TEXT,
    duration_minutes INT CHECK (duration_minutes IS NULL OR duration_minutes > 0),
    order_index      INT NOT NULL DEFAULT 0,
    is_published     BOOLEAN NOT NULL DEFAULT FALSE,
    points_reward    INT NOT NULL DEFAULT 5 CHECK (points_reward >= 0),
    created_by       UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.12 Akademi Bhayangkara — Progres Penyelesaian Materi
CREATE TABLE IF NOT EXISTS public.learning_progress (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id        UUID NOT NULL REFERENCES public.learning_modules(id) ON DELETE CASCADE,
    user_id          UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    progress_percent INT NOT NULL DEFAULT 0 CHECK (progress_percent BETWEEN 0 AND 100),
    is_completed     BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at     TIMESTAMPTZ,
    last_accessed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (module_id, user_id)
);

-- 3.13 Akademi Bhayangkara — Kuis & Evaluasi
CREATE TABLE IF NOT EXISTS public.quizzes (
    id                 UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    module_id          UUID NOT NULL REFERENCES public.learning_modules(id) ON DELETE CASCADE,
    title              TEXT NOT NULL,
    description        TEXT,
    passing_score      NUMERIC(5, 2) NOT NULL DEFAULT 70.00 CHECK (passing_score BETWEEN 0 AND 100),
    max_attempts       INT NOT NULL DEFAULT 3 CHECK (max_attempts > 0),
    time_limit_minutes INT CHECK (time_limit_minutes IS NULL OR time_limit_minutes > 0),
    is_published       BOOLEAN NOT NULL DEFAULT FALSE,
    points_reward      INT NOT NULL DEFAULT 15 CHECK (points_reward >= 0),
    created_by         UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Catatan: Tabel ini tidak diberi izin SELECT langsung bagi anggota agar
--          kolom correct_option_index tidak bocor ke klien. Gunakan RPC.
CREATE TABLE IF NOT EXISTS public.quiz_questions (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quiz_id              UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
    question_text        TEXT NOT NULL,
    options              JSONB NOT NULL, -- contoh: ["Opsi A", "Opsi B", "Opsi C", "Opsi D"]
    correct_option_index INT NOT NULL CHECK (correct_option_index >= 0),
    explanation          TEXT,
    points               INT NOT NULL DEFAULT 1 CHECK (points > 0),
    order_index          INT NOT NULL DEFAULT 0,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.quiz_attempts (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quiz_id      UUID NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
    user_id      UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    answers      JSONB NOT NULL, -- map { "<question_id>": <selected_index> }
    score        NUMERIC(5, 2) NOT NULL CHECK (score BETWEEN 0 AND 100),
    earned_score INT NOT NULL DEFAULT 0,
    max_score    INT NOT NULL DEFAULT 0,
    is_passed    BOOLEAN NOT NULL DEFAULT FALSE,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.14 E-Arsip Dokumen Organisasi
CREATE TABLE IF NOT EXISTS public.archives (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title            TEXT NOT NULL,
    reference_number TEXT,
    category         public.document_category NOT NULL,
    event_id         UUID REFERENCES public.events(id) ON DELETE SET NULL,
    krida_id         UUID REFERENCES public.krida(id) ON DELETE SET NULL,
    document_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    description      TEXT,
    file_path        TEXT NOT NULL,
    mime_type        TEXT,
    file_size_bytes  BIGINT CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
    visibility       public.document_visibility NOT NULL DEFAULT 'pengurus',
    uploaded_by      UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.15 Galeri Dokumentasi Kegiatan
CREATE TABLE IF NOT EXISTS public.media_albums (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id    UUID REFERENCES public.events(id) ON DELETE SET NULL,
    title       TEXT NOT NULL,
    description TEXT,
    category    TEXT NOT NULL DEFAULT 'kegiatan',
    cover_path  TEXT,
    visibility  public.document_visibility NOT NULL DEFAULT 'publik_anggota',
    created_by  UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.media_items (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    album_id    UUID NOT NULL REFERENCES public.media_albums(id) ON DELETE CASCADE,
    file_path   TEXT NOT NULL,
    media_type  TEXT NOT NULL CHECK (media_type IN ('photo', 'video')),
    caption     TEXT,
    uploaded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.16 Aspirasi Anggota
CREATE TABLE IF NOT EXISTS public.aspirations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    category        public.aspiration_category NOT NULL,
    title           TEXT NOT NULL,
    content         TEXT NOT NULL,
    is_anonymous    BOOLEAN NOT NULL DEFAULT FALSE,
    status          public.aspiration_status NOT NULL DEFAULT 'terkirim',
    assigned_to     UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    resolution_note TEXT,
    resolved_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.aspiration_updates (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    aspiration_id UUID NOT NULL REFERENCES public.aspirations(id) ON DELETE CASCADE,
    author_id     UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    status_after  public.aspiration_status NOT NULL,
    note          TEXT NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.17 Notifikasi In-App
CREATE TABLE IF NOT EXISTS public.notifications (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    type       public.notification_type NOT NULL DEFAULT 'sistem',
    title      TEXT NOT NULL,
    body       TEXT NOT NULL,
    data       JSONB NOT NULL DEFAULT '{}'::JSONB,
    is_read    BOOLEAN NOT NULL DEFAULT FALSE,
    read_at    TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 3.18 Saka Point & Penghargaan
CREATE TABLE IF NOT EXISTS public.point_transactions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    points          INT NOT NULL CHECK (points <> 0),
    source_type     public.point_source_type NOT NULL,
    source_id       UUID,
    description     TEXT NOT NULL,
    awarded_by      UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    is_verified     BOOLEAN NOT NULL DEFAULT TRUE,
    idempotency_key TEXT UNIQUE,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.badges (
    id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code                 TEXT NOT NULL UNIQUE,
    name                 TEXT NOT NULL,
    description          TEXT NOT NULL,
    icon_path            TEXT,
    min_points           INT CHECK (min_points IS NULL OR min_points >= 0),
    criteria_description TEXT,
    is_active            BOOLEAN NOT NULL DEFAULT TRUE,
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.member_badges (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id    UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    badge_id   UUID NOT NULL REFERENCES public.badges(id) ON DELETE CASCADE,
    awarded_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    note       TEXT,
    awarded_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (user_id, badge_id)
);

-- 3.19 Audit Log (Append-Only)
CREATE TABLE IF NOT EXISTS public.audit_logs (
    id          BIGSERIAL PRIMARY KEY,
    actor_id    UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    actor_role  public.app_role,
    action      TEXT NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
    table_name  TEXT NOT NULL,
    record_id   TEXT,
    old_data    JSONB,
    new_data    JSONB,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- =============================================================================
-- 4. INDEXES
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_profiles_role_status ON public.profiles(role, status);
CREATE INDEX IF NOT EXISTS idx_profiles_krida ON public.profiles(krida_id);
CREATE INDEX IF NOT EXISTS idx_profiles_pangkalan ON public.profiles(pangkalan_id);
CREATE INDEX IF NOT EXISTS idx_fcm_tokens_user ON public.user_fcm_tokens(user_id);

CREATE INDEX IF NOT EXISTS idx_announcements_published ON public.announcements(published_at DESC);
CREATE INDEX IF NOT EXISTS idx_events_start_status ON public.events(start_at, status);
CREATE INDEX IF NOT EXISTS idx_events_krida ON public.events(krida_id);
CREATE INDEX IF NOT EXISTS idx_event_registrations_user ON public.event_registrations(user_id);

CREATE INDEX IF NOT EXISTS idx_qr_sessions_event_valid ON public.attendance_qr_sessions(event_id, valid_until DESC);
CREATE INDEX IF NOT EXISTS idx_attendance_user_date ON public.attendance_records(user_id, checked_in_at DESC);
CREATE INDEX IF NOT EXISTS idx_attendance_event ON public.attendance_records(event_id);
CREATE INDEX IF NOT EXISTS idx_leave_requests_status ON public.leave_requests(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_leave_requests_user ON public.leave_requests(user_id);

CREATE INDEX IF NOT EXISTS idx_learning_modules_krida_pub ON public.learning_modules(krida_id, is_published, order_index);
CREATE INDEX IF NOT EXISTS idx_learning_progress_user ON public.learning_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_quiz ON public.quiz_questions(quiz_id, order_index);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_user_quiz ON public.quiz_attempts(user_id, quiz_id);

CREATE INDEX IF NOT EXISTS idx_archives_cat_date ON public.archives(category, document_date DESC);
CREATE INDEX IF NOT EXISTS idx_archives_krida ON public.archives(krida_id);
CREATE INDEX IF NOT EXISTS idx_media_items_album ON public.media_items(album_id);

CREATE INDEX IF NOT EXISTS idx_aspirations_status_date ON public.aspirations(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_aspirations_user ON public.aspirations(user_id);
CREATE INDEX IF NOT EXISTS idx_aspiration_updates_aspiration ON public.aspiration_updates(aspiration_id, created_at);

CREATE INDEX IF NOT EXISTS idx_notifications_user_unread ON public.notifications(user_id, is_read, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_point_tx_user_date ON public.point_transactions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_member_badges_user ON public.member_badges(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_table_time ON public.audit_logs(table_name, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_logs_actor ON public.audit_logs(actor_id, created_at DESC);

-- =============================================================================
-- 5. HELPER FUNCTIONS (ROLE & AUTH CONTEXT)
-- =============================================================================

CREATE OR REPLACE FUNCTION public.current_user_role()
RETURNS public.app_role
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT p.role
    FROM public.profiles p
    WHERE p.id = auth.uid()
      AND p.is_active = TRUE;
$$;

CREATE OR REPLACE FUNCTION public.current_user_krida_id()
RETURNS UUID
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT p.krida_id
    FROM public.profiles p
    WHERE p.id = auth.uid()
      AND p.is_active = TRUE;
$$;

CREATE OR REPLACE FUNCTION public.is_active_member()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = auth.uid()
          AND p.is_active = TRUE
          AND p.status = 'aktif'
    );
$$;

CREATE OR REPLACE FUNCTION public.is_admin_or_pamong()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT COALESCE(public.current_user_role() IN ('super_admin', 'pamong'), FALSE);
$$;

CREATE OR REPLACE FUNCTION public.is_pengurus()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT COALESCE(public.current_user_role() IN ('super_admin', 'pamong', 'dewan_saka'), FALSE);
$$;

CREATE OR REPLACE FUNCTION public.is_pengurus_or_krida()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT COALESCE(
        public.current_user_role() IN ('super_admin', 'pamong', 'dewan_saka', 'pemimpin_krida'),
        FALSE
    );
$$;

-- Helper hash token SHA-256 native PostgreSQL (bebas isu schema pgcrypto)
CREATE OR REPLACE FUNCTION public.hash_token_sha256(p_token TEXT)
RETURNS TEXT
LANGUAGE sql
IMMUTABLE
SET search_path = ''
AS $$
    SELECT encode(sha256(convert_to(p_token, 'UTF8')), 'hex');
$$;

-- =============================================================================
-- 6. TRIGGER FUNCTIONS
-- =============================================================================

-- 6.1 Auto update timestamp updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

-- 6.2 Buat profil otomatis saat user mendaftar di Supabase Auth
-- Selalu memaksa role='anggota' & status='pending_verification' (anti privilege escalation)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_full_name TEXT;
    v_phone     TEXT;
BEGIN
    v_full_name := NULLIF(trim(COALESCE(NEW.raw_user_meta_data->>'full_name', '')), '');
    IF v_full_name IS NULL THEN
        v_full_name := split_part(COALESCE(NEW.email, 'Anggota Baru'), '@', 1);
    END IF;
    v_phone := NULLIF(trim(COALESCE(NEW.raw_user_meta_data->>'phone', '')), '');

    INSERT INTO public.profiles (
        id,
        full_name,
        email,
        phone,
        role,
        status,
        is_active
    )
    VALUES (
        NEW.id,
        v_full_name,
        COALESCE(NEW.email, ''),
        v_phone,
        'anggota',
        'pending_verification',
        TRUE
    )
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 6.3 Lindungi kolom istimewa di profiles agar tidak bisa diubah sendiri oleh anggota
CREATE OR REPLACE FUNCTION public.protect_profile_privileged_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    -- Izinkan migrasi / SQL Editor / service_role / super_admin / RPC resmi
    IF auth.uid() IS NULL
       OR COALESCE(auth.jwt()->>'role', '') = 'service_role'
       OR current_setting('app.bypass_profile_guard', TRUE) = 'true'
       OR public.current_user_role() = 'super_admin' THEN
        RETURN NEW;
    END IF;

    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.status IS DISTINCT FROM OLD.status
       OR NEW.nomor_anggota IS DISTINCT FROM OLD.nomor_anggota
       OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
       OR NEW.verified_at IS DISTINCT FROM OLD.verified_at
       OR NEW.digital_card_token IS DISTINCT FROM OLD.digital_card_token
       OR NEW.is_active IS DISTINCT FROM OLD.is_active
       OR NEW.email IS DISTINCT FROM OLD.email THEN
        RAISE EXCEPTION 'Tidak memiliki izin untuk mengubah kolom status/role/verifikasi keanggotaan.'
            USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
END;
$$;

-- 6.4 Lindungi isi notifikasi agar pengguna hanya bisa menandai sudah dibaca
CREATE OR REPLACE FUNCTION public.protect_notification_immutable_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF auth.uid() IS NULL
       OR COALESCE(auth.jwt()->>'role', '') = 'service_role'
       OR public.is_pengurus() THEN
        RETURN NEW;
    END IF;

    IF NEW.user_id IS DISTINCT FROM OLD.user_id
       OR NEW.type IS DISTINCT FROM OLD.type
       OR NEW.title IS DISTINCT FROM OLD.title
       OR NEW.body IS DISTINCT FROM OLD.body
       OR NEW.data IS DISTINCT FROM OLD.data
       OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
        RAISE EXCEPTION 'Hanya status baca notifikasi yang dapat diperbarui.'
            USING ERRCODE = '42501';
    END IF;

    IF NEW.is_read = TRUE AND OLD.is_read = FALSE AND NEW.read_at IS NULL THEN
        NEW.read_at := now();
    END IF;

    RETURN NEW;
END;
$$;

-- 6.5 Generic Audit Log Trigger (menghapus token rahasia dari JSON log)
CREATE OR REPLACE FUNCTION public.fn_audit_log()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_actor_id   UUID;
    v_actor_role public.app_role;
    v_record_id  TEXT;
    v_old_data   JSONB;
    v_new_data   JSONB;
BEGIN
    v_actor_id := auth.uid();
    IF v_actor_id IS NOT NULL THEN
        SELECT p.role INTO v_actor_role FROM public.profiles p WHERE p.id = v_actor_id;
    END IF;

    IF TG_OP = 'INSERT' THEN
        v_new_data := to_jsonb(NEW) - 'digital_card_token' - 'token_hash' - 'fcm_token';
        v_record_id := v_new_data->>'id';
    ELSIF TG_OP = 'UPDATE' THEN
        v_old_data := to_jsonb(OLD) - 'digital_card_token' - 'token_hash' - 'fcm_token';
        v_new_data := to_jsonb(NEW) - 'digital_card_token' - 'token_hash' - 'fcm_token';
        v_record_id := COALESCE(v_new_data->>'id', v_old_data->>'id');
    ELSIF TG_OP = 'DELETE' THEN
        v_old_data := to_jsonb(OLD) - 'digital_card_token' - 'token_hash' - 'fcm_token';
        v_record_id := v_old_data->>'id';
    END IF;

    INSERT INTO public.audit_logs (
        actor_id,
        actor_role,
        action,
        table_name,
        record_id,
        old_data,
        new_data
    ) VALUES (
        v_actor_id,
        v_actor_role,
        TG_OP,
        TG_TABLE_NAME,
        v_record_id,
        v_old_data,
        v_new_data
    );

    RETURN COALESCE(NEW, OLD);
END;
$$;

-- Pasang trigger updated_at
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'pangkalan', 'krida', 'profiles', 'user_fcm_tokens', 'announcements',
        'events', 'event_registrations', 'attendance_records', 'leave_requests',
        'learning_modules', 'learning_progress', 'quizzes', 'quiz_questions',
        'archives', 'media_albums', 'aspirations', 'badges'
    ]
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS trg_%I_updated_at ON public.%I;', t, t);
        EXECUTE format(
            'CREATE TRIGGER trg_%I_updated_at BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();',
            t, t
        );
    END LOOP;
END $$;

-- Pasang trigger guard kolom khusus
DROP TRIGGER IF EXISTS trg_profiles_protect_cols ON public.profiles;
CREATE TRIGGER trg_profiles_protect_cols
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.protect_profile_privileged_columns();

DROP TRIGGER IF EXISTS trg_notifications_protect_cols ON public.notifications;
CREATE TRIGGER trg_notifications_protect_cols
    BEFORE UPDATE ON public.notifications
    FOR EACH ROW EXECUTE FUNCTION public.protect_notification_immutable_columns();

-- Pasang audit log pada tabel penting
DO $$
DECLARE
    t TEXT;
BEGIN
    FOREACH t IN ARRAY ARRAY[
        'profiles', 'events', 'attendance_records', 'leave_requests',
        'archives', 'aspirations', 'point_transactions', 'member_badges'
    ]
    LOOP
        EXECUTE format('DROP TRIGGER IF EXISTS trg_%I_audit ON public.%I;', t, t);
        EXECUTE format(
            'CREATE TRIGGER trg_%I_audit AFTER INSERT OR UPDATE OR DELETE ON public.%I FOR EACH ROW EXECUTE FUNCTION public.fn_audit_log();',
            t, t
        );
    END LOOP;
END $$;

-- =============================================================================
-- 7. TRANSACTIONAL RPC FUNCTIONS (ANTI-MANIPULASI)
-- =============================================================================

-- 7.1 Verifikasi Anggota Baru & Penerbitan Nomor Anggota Internal
CREATE OR REPLACE FUNCTION public.rpc_verify_member(
    p_user_id       UUID,
    p_nomor_anggota TEXT,
    p_krida_id      UUID DEFAULT NULL,
    p_pangkalan_id  UUID DEFAULT NULL
)
RETURNS public.profiles
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_updated public.profiles;
BEGIN
    IF NOT public.is_pengurus() THEN
        RAISE EXCEPTION 'Hanya Super Admin, Pamong, atau Dewan Saka yang dapat memverifikasi anggota.'
            USING ERRCODE = '42501';
    END IF;

    PERFORM set_config('app.bypass_profile_guard', 'true', TRUE);

    UPDATE public.profiles
    SET status        = 'aktif',
        nomor_anggota = trim(p_nomor_anggota),
        krida_id      = COALESCE(p_krida_id, krida_id),
        pangkalan_id  = COALESCE(p_pangkalan_id, pangkalan_id),
        verified_by   = auth.uid(),
        verified_at   = now(),
        digital_card_token = COALESCE(digital_card_token, replace(gen_random_uuid()::TEXT, '-', ''))
    WHERE id = p_user_id
    RETURNING * INTO v_updated;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Profil anggota tidak ditemukan.' USING ERRCODE = 'P0002';
    END IF;

    INSERT INTO public.notifications (user_id, type, title, body, data)
    VALUES (
        p_user_id,
        'sistem',
        'Akun Anggota Diverifikasi',
        format('Selamat! Akun Bhayangkara Connect Anda telah aktif dengan nomor anggota %s.', v_updated.nomor_anggota),
        jsonb_build_object('nomor_anggota', v_updated.nomor_anggota)
    );

    RETURN v_updated;
END;
$$;

-- 7.2 Buat Sesi QR Presensi Dinamis (Menyimpan hash SHA-256)
CREATE OR REPLACE FUNCTION public.rpc_create_qr_session(
    p_event_id    UUID,
    p_raw_token   TEXT,
    p_ttl_minutes INT DEFAULT 5
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_event_krida UUID;
    v_session_id  UUID;
BEGIN
    IF p_raw_token IS NULL OR length(trim(p_raw_token)) < 16 THEN
        RAISE EXCEPTION 'Token QR minimal 16 karakter.' USING ERRCODE = '22023';
    END IF;

    SELECT e.krida_id INTO v_event_krida
    FROM public.events e
    WHERE e.id = p_event_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kegiatan tidak ditemukan.' USING ERRCODE = 'P0002';
    END IF;

    IF NOT (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND v_event_krida IS NOT NULL
            AND v_event_krida = public.current_user_krida_id()
        )
    ) THEN
        RAISE EXCEPTION 'Tidak berwenang membuat sesi QR untuk kegiatan ini.'
            USING ERRCODE = '42501';
    END IF;

    INSERT INTO public.attendance_qr_sessions (
        event_id,
        token_hash,
        valid_from,
        valid_until,
        created_by
    ) VALUES (
        p_event_id,
        public.hash_token_sha256(trim(p_raw_token)),
        now(),
        now() + make_interval(mins => GREATEST(1, LEAST(p_ttl_minutes, 60))),
        auth.uid()
    )
    RETURNING id INTO v_session_id;

    RETURN v_session_id;
END;
$$;

-- 7.3 Check-In Presensi via Scan QR Code + Auto-Award Saka Point
CREATE OR REPLACE FUNCTION public.rpc_check_in_with_qr(
    p_event_id UUID,
    p_qr_token TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id       UUID := auth.uid();
    v_event         public.events;
    v_qr_session    public.attendance_qr_sessions;
    v_attendance_id UUID;
    v_points_added  INT := 0;
    v_idem_key      TEXT;
BEGIN
    IF v_user_id IS NULL OR NOT public.is_active_member() THEN
        RAISE EXCEPTION 'Hanya anggota aktif yang dapat melakukan presensi QR.'
            USING ERRCODE = '42501';
    END IF;

    SELECT * INTO v_event FROM public.events WHERE id = p_event_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kegiatan tidak ditemukan.' USING ERRCODE = 'P0002';
    END IF;

    IF v_event.status IN ('draft', 'dibatalkan') THEN
        RAISE EXCEPTION 'Presensi tidak tersedia untuk kegiatan ini.' USING ERRCODE = '22023';
    END IF;

    IF (v_event.check_in_open_at IS NOT NULL AND now() < v_event.check_in_open_at)
       OR (v_event.check_in_close_at IS NOT NULL AND now() > v_event.check_in_close_at) THEN
        RAISE EXCEPTION 'Di luar jendela waktu presensi kegiatan.' USING ERRCODE = '22023';
    END IF;

    SELECT * INTO v_qr_session
    FROM public.attendance_qr_sessions s
    WHERE s.event_id = p_event_id
      AND s.token_hash = public.hash_token_sha256(trim(p_qr_token))
      AND s.is_revoked = FALSE
      AND now() BETWEEN s.valid_from AND s.valid_until
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kode QR tidak valid atau sudah kedaluwarsa.' USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.attendance_records (
        event_id,
        user_id,
        qr_session_id,
        status,
        verification_method
    ) VALUES (
        p_event_id,
        v_user_id,
        v_qr_session.id,
        'hadir',
        'qr'
    )
    ON CONFLICT (event_id, user_id) DO NOTHING
    RETURNING id INTO v_attendance_id;

    IF v_attendance_id IS NULL THEN
        RAISE EXCEPTION 'Kehadiran Anda untuk kegiatan ini sudah tercatat.' USING ERRCODE = '23505';
    END IF;

    -- Sinkronkan status pendaftaran jika sebelumnya terdaftar
    UPDATE public.event_registrations
    SET status = 'hadir'
    WHERE event_id = p_event_id AND user_id = v_user_id;

    -- Berikan Saka Point otomatis dengan idempotency key
    IF v_event.points_reward > 0 THEN
        v_idem_key := format('attendance:%s:%s', p_event_id, v_user_id);
        INSERT INTO public.point_transactions (
            user_id, points, source_type, source_id, description, idempotency_key
        ) VALUES (
            v_user_id,
            v_event.points_reward,
            'presensi',
            p_event_id,
            format('Presensi QR kegiatan: %s', v_event.title),
            v_idem_key
        )
        ON CONFLICT (idempotency_key) DO NOTHING;

        IF FOUND THEN
            v_points_added := v_event.points_reward;
        END IF;
    END IF;

    RETURN jsonb_build_object(
        'attendance_id', v_attendance_id,
        'event_id', p_event_id,
        'status', 'hadir',
        'points_awarded', v_points_added
    );
END;
$$;

-- 7.4 Persetujuan / Penolakan Izin oleh Pengurus
CREATE OR REPLACE FUNCTION public.rpc_review_leave_request(
    p_request_id  UUID,
    p_decision    public.leave_request_status,
    p_review_note TEXT DEFAULT NULL
)
RETURNS public.leave_requests
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_req          public.leave_requests;
    v_event_krida  UUID;
    v_event_title  TEXT;
BEGIN
    IF p_decision NOT IN ('disetujui', 'ditolak') THEN
        RAISE EXCEPTION 'Keputusan harus disetujui atau ditolak.' USING ERRCODE = '22023';
    END IF;

    SELECT * INTO v_req FROM public.leave_requests WHERE id = p_request_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Pengajuan izin tidak ditemukan.' USING ERRCODE = 'P0002';
    END IF;

    SELECT e.krida_id, e.title INTO v_event_krida, v_event_title
    FROM public.events e WHERE e.id = v_req.event_id;

    IF NOT (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND v_event_krida IS NOT NULL
            AND v_event_krida = public.current_user_krida_id()
        )
    ) THEN
        RAISE EXCEPTION 'Tidak memiliki kewenangan memverifikasi izin ini.'
            USING ERRCODE = '42501';
    END IF;

    UPDATE public.leave_requests
    SET status      = p_decision,
        reviewed_by = auth.uid(),
        reviewed_at = now(),
        review_note = p_review_note
    WHERE id = p_request_id
    RETURNING * INTO v_req;

    IF p_decision = 'disetujui' THEN
        INSERT INTO public.attendance_records (
            event_id, user_id, status, verification_method, verified_by, notes
        ) VALUES (
            v_req.event_id,
            v_req.user_id,
            v_req.reason_type::public.attendance_status,
            'izin_disetujui',
            auth.uid(),
            COALESCE(p_review_note, v_req.reason_text)
        )
        ON CONFLICT (event_id, user_id) DO UPDATE
        SET status              = EXCLUDED.status,
            verification_method = EXCLUDED.verification_method,
            verified_by         = EXCLUDED.verified_by,
            notes               = EXCLUDED.notes;
    END IF;

    INSERT INTO public.notifications (user_id, type, title, body, data)
    VALUES (
        v_req.user_id,
        'status_izin',
        format('Pengajuan %s %s', initcap(v_req.reason_type), initcap(p_decision::TEXT)),
        format('Pengajuan %s Anda untuk "%s" telah %s.', v_req.reason_type, v_event_title, p_decision::TEXT),
        jsonb_build_object('leave_request_id', v_req.id, 'event_id', v_req.event_id, 'status', p_decision)
    );

    RETURN v_req;
END;
$$;

-- 7.5 Ambil Soal Kuis Tanpa Kunci Jawaban (untuk Anggota)
CREATE OR REPLACE FUNCTION public.rpc_get_quiz_questions(p_quiz_id UUID)
RETURNS TABLE (
    id            UUID,
    quiz_id       UUID,
    question_text TEXT,
    options       JSONB,
    points        INT,
    order_index   INT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Autentikasi diperlukan.' USING ERRCODE = '42501';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM public.quizzes q
        WHERE q.id = p_quiz_id
          AND (q.is_published = TRUE OR public.is_pengurus_or_krida())
    ) THEN
        RAISE EXCEPTION 'Kuis tidak ditemukan atau belum dipublikasikan.' USING ERRCODE = 'P0002';
    END IF;

    RETURN QUERY
    SELECT qq.id, qq.quiz_id, qq.question_text, qq.options, qq.points, qq.order_index
    FROM public.quiz_questions qq
    WHERE qq.quiz_id = p_quiz_id
    ORDER BY qq.order_index ASC, qq.created_at ASC;
END;
$$;

-- 7.6 Kirim & Nilai Kuis di Sisi Server + Auto-Complete Modul & Saka Point
CREATE OR REPLACE FUNCTION public.rpc_submit_quiz(
    p_quiz_id UUID,
    p_answers JSONB -- contoh: { "uuid-soal": 2 }
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id        UUID := auth.uid();
    v_quiz           public.quizzes;
    v_attempt_count  INT;
    v_max_score      INT := 0;
    v_earned_score   INT := 0;
    v_score_pct      NUMERIC(5, 2) := 0;
    v_is_passed      BOOLEAN := FALSE;
    v_attempt_id     UUID;
    v_points_awarded INT := 0;
    v_q              RECORD;
    v_user_choice    INT;
BEGIN
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Autentikasi diperlukan.' USING ERRCODE = '42501';
    END IF;

    SELECT * INTO v_quiz FROM public.quizzes WHERE id = p_quiz_id AND is_published = TRUE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Kuis tidak ditemukan atau belum tersedia.' USING ERRCODE = 'P0002';
    END IF;

    SELECT COUNT(*) INTO v_attempt_count
    FROM public.quiz_attempts
    WHERE quiz_id = p_quiz_id AND user_id = v_user_id;

    IF v_attempt_count >= v_quiz.max_attempts THEN
        RAISE EXCEPTION 'Batas maksimal percobaan kuis (% kali) telah tercapai.', v_quiz.max_attempts
            USING ERRCODE = '22023';
    END IF;

    FOR v_q IN
        SELECT id, correct_option_index, points
        FROM public.quiz_questions
        WHERE quiz_id = p_quiz_id
    LOOP
        v_max_score := v_max_score + v_q.points;
        IF p_answers ? v_q.id::TEXT THEN
            v_user_choice := (p_answers->>v_q.id::TEXT)::INT;
            IF v_user_choice = v_q.correct_option_index THEN
                v_earned_score := v_earned_score + v_q.points;
            END IF;
        END IF;
    END LOOP;

    IF v_max_score = 0 THEN
        RAISE EXCEPTION 'Kuis belum memiliki soal.' USING ERRCODE = '22023';
    END IF;

    v_score_pct := ROUND((v_earned_score::NUMERIC / v_max_score::NUMERIC) * 100, 2);
    v_is_passed := (v_score_pct >= v_quiz.passing_score);

    INSERT INTO public.quiz_attempts (
        quiz_id, user_id, answers, score, earned_score, max_score, is_passed
    ) VALUES (
        p_quiz_id, v_user_id, p_answers, v_score_pct, v_earned_score, v_max_score, v_is_passed
    )
    RETURNING id INTO v_attempt_id;

    IF v_is_passed THEN
        INSERT INTO public.learning_progress (
            module_id, user_id, progress_percent, is_completed, completed_at, last_accessed_at
        ) VALUES (
            v_quiz.module_id, v_user_id, 100, TRUE, now(), now()
        )
        ON CONFLICT (module_id, user_id) DO UPDATE
        SET progress_percent = 100,
            is_completed     = TRUE,
            completed_at     = COALESCE(public.learning_progress.completed_at, now()),
            last_accessed_at = now();

        IF v_quiz.points_reward > 0 THEN
            INSERT INTO public.point_transactions (
                user_id, points, source_type, source_id, description, idempotency_key
            ) VALUES (
                v_user_id,
                v_quiz.points_reward,
                'kuis',
                p_quiz_id,
                format('Lulus kuis Akademi Bhayangkara: %s', v_quiz.title),
                format('quiz:%s:%s', p_quiz_id, v_user_id)
            )
            ON CONFLICT (idempotency_key) DO NOTHING;

            IF FOUND THEN
                v_points_awarded := v_quiz.points_reward;
            END IF;
        END IF;
    END IF;

    RETURN jsonb_build_object(
        'attempt_id', v_attempt_id,
        'score', v_score_pct,
        'earned_score', v_earned_score,
        'max_score', v_max_score,
        'is_passed', v_is_passed,
        'points_awarded', v_points_awarded
    );
END;
$$;

-- 7.7 Pemberian / Koreksi Saka Point Terverifikasi oleh Pengurus
CREATE OR REPLACE FUNCTION public.rpc_award_points(
    p_user_id         UUID,
    p_points          INT,
    p_description     TEXT,
    p_source_type     public.point_source_type DEFAULT 'kontribusi_khusus',
    p_source_id       UUID DEFAULT NULL,
    p_idempotency_key TEXT DEFAULT NULL
)
RETURNS public.point_transactions
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_tx public.point_transactions;
BEGIN
    IF NOT public.is_pengurus() THEN
        RAISE EXCEPTION 'Hanya pengurus berwenang yang dapat memberikan atau mengoreksi Saka Point.'
            USING ERRCODE = '42501';
    END IF;

    IF p_points = 0 THEN
        RAISE EXCEPTION 'Nilai poin tidak boleh nol.' USING ERRCODE = '22023';
    END IF;

    INSERT INTO public.point_transactions (
        user_id, points, source_type, source_id, description, awarded_by, is_verified, idempotency_key
    ) VALUES (
        p_user_id, p_points, p_source_type, p_source_id, trim(p_description), auth.uid(), TRUE, p_idempotency_key
    )
    RETURNING * INTO v_tx;

    INSERT INTO public.notifications (user_id, type, title, body, data)
    VALUES (
        p_user_id,
        'poin',
        'Pembaruan Saka Point',
        format('%s%s poin: %s', CASE WHEN p_points > 0 THEN '+' ELSE '' END, p_points, trim(p_description)),
        jsonb_build_object('transaction_id', v_tx.id, 'points', p_points)
    );

    RETURN v_tx;
END;
$$;

-- Batasi hak eksekusi RPC (tidak terbuka untuk anon)
REVOKE ALL ON FUNCTION public.rpc_verify_member(UUID, TEXT, UUID, UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_create_qr_session(UUID, TEXT, INT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_check_in_with_qr(UUID, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_review_leave_request(UUID, public.leave_request_status, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_get_quiz_questions(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_submit_quiz(UUID, JSONB) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.rpc_award_points(UUID, INT, TEXT, public.point_source_type, UUID, TEXT) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.rpc_verify_member(UUID, TEXT, UUID, UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_create_qr_session(UUID, TEXT, INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_check_in_with_qr(UUID, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_review_leave_request(UUID, public.leave_request_status, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_get_quiz_questions(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_submit_quiz(UUID, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_award_points(UUID, INT, TEXT, public.point_source_type, UUID, TEXT) TO authenticated;

-- =============================================================================
-- 8. REPORTING & PRIVACY-SAFE VIEWS (security_invoker = true)
-- =============================================================================

-- 8.1 Total Saka Point per Anggota
CREATE OR REPLACE VIEW public.v_member_point_totals
WITH (security_invoker = true)
AS
SELECT
    p.id AS user_id,
    p.nomor_anggota,
    p.full_name,
    p.krida_id,
    p.status,
    COALESCE(SUM(pt.points) FILTER (WHERE pt.is_verified = TRUE), 0)::INT AS total_points,
    COUNT(pt.id) FILTER (WHERE pt.is_verified = TRUE)::INT AS total_transactions
FROM public.profiles p
LEFT JOIN public.point_transactions pt ON pt.user_id = p.id
GROUP BY p.id, p.nomor_anggota, p.full_name, p.krida_id, p.status;

-- 8.2 Ringkasan Kehadiran per Kegiatan (untuk Laporan PDF/Excel)
CREATE OR REPLACE VIEW public.v_event_attendance_summary
WITH (security_invoker = true)
AS
SELECT
    e.id AS event_id,
    e.title,
    e.event_type,
    e.start_at,
    e.krida_id,
    COUNT(ar.id) FILTER (WHERE ar.status = 'hadir')::INT AS total_hadir,
    COUNT(ar.id) FILTER (WHERE ar.status = 'izin')::INT  AS total_izin,
    COUNT(ar.id) FILTER (WHERE ar.status = 'sakit')::INT AS total_sakit,
    COUNT(ar.id) FILTER (WHERE ar.status = 'alpha')::INT AS total_alpha,
    COUNT(ar.id)::INT AS total_tercatat
FROM public.events e
LEFT JOIN public.attendance_records ar ON ar.event_id = e.id
GROUP BY e.id, e.title, e.event_type, e.start_at, e.krida_id;

-- 8.3 Ringkasan Kehadiran per Anggota
CREATE OR REPLACE VIEW public.v_member_attendance_summary
WITH (security_invoker = true)
AS
SELECT
    p.id AS user_id,
    p.nomor_anggota,
    p.full_name,
    p.krida_id,
    COUNT(ar.id) FILTER (WHERE ar.status = 'hadir')::INT AS total_hadir,
    COUNT(ar.id) FILTER (WHERE ar.status = 'izin')::INT  AS total_izin,
    COUNT(ar.id) FILTER (WHERE ar.status = 'sakit')::INT AS total_sakit,
    COUNT(ar.id) FILTER (WHERE ar.status = 'alpha')::INT AS total_alpha,
    COUNT(ar.id)::INT AS total_record
FROM public.profiles p
LEFT JOIN public.attendance_records ar ON ar.user_id = p.id
GROUP BY p.id, p.nomor_anggota, p.full_name, p.krida_id;

-- 8.4 View Aspirasi Aman (Menyembunyikan identitas pengirim anonim bagi Dewan Saka)
CREATE OR REPLACE VIEW public.v_aspirations_safe
WITH (security_invoker = true)
AS
SELECT
    a.id,
    CASE
        WHEN a.is_anonymous
             AND a.user_id <> auth.uid()
             AND NOT public.is_admin_or_pamong()
        THEN NULL
        ELSE a.user_id
    END AS user_id,
    a.category,
    a.title,
    a.content,
    a.is_anonymous,
    a.status,
    a.assigned_to,
    a.resolution_note,
    a.resolved_at,
    a.created_at,
    a.updated_at
FROM public.aspirations a;

-- =============================================================================
-- 9. ROW LEVEL SECURITY (RLS) POLICIES
-- =============================================================================

ALTER TABLE public.pangkalan ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.krida ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_fcm_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_qr_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leave_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.learning_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.archives ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_albums ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.media_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.aspirations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.aspiration_updates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.point_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.member_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- 9.1 Pangkalan & Krida
DROP POLICY IF EXISTS pangkalan_select_auth ON public.pangkalan;
CREATE POLICY pangkalan_select_auth ON public.pangkalan
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS pangkalan_manage_admin ON public.pangkalan;
CREATE POLICY pangkalan_manage_admin ON public.pangkalan
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

DROP POLICY IF EXISTS krida_select_auth ON public.krida;
CREATE POLICY krida_select_auth ON public.krida
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS krida_manage_admin ON public.krida;
CREATE POLICY krida_manage_admin ON public.krida
    FOR ALL TO authenticated
    USING (public.current_user_role() = 'super_admin')
    WITH CHECK (public.current_user_role() = 'super_admin');

-- 9.2 Profiles
DROP POLICY IF EXISTS profiles_select_policy ON public.profiles;
CREATE POLICY profiles_select_policy ON public.profiles
    FOR SELECT TO authenticated
    USING (
        id = auth.uid()
        OR public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND krida_id IS NOT NULL
            AND krida_id = public.current_user_krida_id()
        )
    );

DROP POLICY IF EXISTS profiles_update_self_or_admin ON public.profiles;
CREATE POLICY profiles_update_self_or_admin ON public.profiles
    FOR UPDATE TO authenticated
    USING (id = auth.uid() OR public.current_user_role() = 'super_admin')
    WITH CHECK (id = auth.uid() OR public.current_user_role() = 'super_admin');

-- 9.3 FCM Tokens
DROP POLICY IF EXISTS fcm_tokens_own_all ON public.user_fcm_tokens;
CREATE POLICY fcm_tokens_own_all ON public.user_fcm_tokens
    FOR ALL TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

-- 9.4 Announcements
DROP POLICY IF EXISTS announcements_select_policy ON public.announcements;
CREATE POLICY announcements_select_policy ON public.announcements
    FOR SELECT TO authenticated
    USING (
        public.is_pengurus()
        OR (
            published_at <= now()
            AND (expires_at IS NULL OR expires_at > now())
            AND (target_roles IS NULL OR public.current_user_role() = ANY(target_roles))
            AND (target_krida_id IS NULL OR target_krida_id = public.current_user_krida_id())
        )
    );

DROP POLICY IF EXISTS announcements_manage_pengurus ON public.announcements;
CREATE POLICY announcements_manage_pengurus ON public.announcements
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

-- 9.5 Events
DROP POLICY IF EXISTS events_select_policy ON public.events;
CREATE POLICY events_select_policy ON public.events
    FOR SELECT TO authenticated
    USING (
        public.is_pengurus()
        OR (
            status <> 'draft'
            AND (krida_id IS NULL OR krida_id = public.current_user_krida_id() OR public.current_user_role() = 'pemimpin_krida')
        )
    );

DROP POLICY IF EXISTS events_manage_policy ON public.events;
CREATE POLICY events_manage_policy ON public.events
    FOR ALL TO authenticated
    USING (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND krida_id IS NOT NULL
            AND krida_id = public.current_user_krida_id()
        )
    )
    WITH CHECK (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND krida_id IS NOT NULL
            AND krida_id = public.current_user_krida_id()
        )
    );

-- 9.6 Event Registrations
DROP POLICY IF EXISTS event_reg_select_policy ON public.event_registrations;
CREATE POLICY event_reg_select_policy ON public.event_registrations
    FOR SELECT TO authenticated
    USING (
        user_id = auth.uid()
        OR public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND EXISTS (
                SELECT 1 FROM public.events e
                WHERE e.id = event_id AND e.krida_id = public.current_user_krida_id()
            )
        )
    );

DROP POLICY IF EXISTS event_reg_insert_self ON public.event_registrations;
CREATE POLICY event_reg_insert_self ON public.event_registrations
    FOR INSERT TO authenticated
    WITH CHECK (
        user_id = auth.uid()
        AND public.is_active_member()
        AND status = 'terdaftar'
    );

DROP POLICY IF EXISTS event_reg_update_policy ON public.event_registrations;
CREATE POLICY event_reg_update_policy ON public.event_registrations
    FOR UPDATE TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus())
    WITH CHECK (
        public.is_pengurus()
        OR (user_id = auth.uid() AND status IN ('terdaftar', 'dibatalkan'))
    );

-- 9.7 Attendance QR Sessions (tertutup untuk anggota; hanya pengurus/pemimpin krida)
DROP POLICY IF EXISTS qr_sessions_manage_policy ON public.attendance_qr_sessions;
CREATE POLICY qr_sessions_manage_policy ON public.attendance_qr_sessions
    FOR ALL TO authenticated
    USING (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND EXISTS (
                SELECT 1 FROM public.events e
                WHERE e.id = event_id AND e.krida_id = public.current_user_krida_id()
            )
        )
    )
    WITH CHECK (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND EXISTS (
                SELECT 1 FROM public.events e
                WHERE e.id = event_id AND e.krida_id = public.current_user_krida_id()
            )
        )
    );

-- 9.8 Attendance Records
DROP POLICY IF EXISTS attendance_select_policy ON public.attendance_records;
CREATE POLICY attendance_select_policy ON public.attendance_records
    FOR SELECT TO authenticated
    USING (
        user_id = auth.uid()
        OR public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND EXISTS (
                SELECT 1 FROM public.profiles p
                WHERE p.id = user_id AND p.krida_id = public.current_user_krida_id()
            )
        )
    );

DROP POLICY IF EXISTS attendance_manage_pengurus ON public.attendance_records;
CREATE POLICY attendance_manage_pengurus ON public.attendance_records
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

-- 9.9 Leave Requests
DROP POLICY IF EXISTS leave_select_policy ON public.leave_requests;
CREATE POLICY leave_select_policy ON public.leave_requests
    FOR SELECT TO authenticated
    USING (
        user_id = auth.uid()
        OR public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND EXISTS (
                SELECT 1 FROM public.profiles p
                WHERE p.id = user_id AND p.krida_id = public.current_user_krida_id()
            )
        )
    );

DROP POLICY IF EXISTS leave_insert_self ON public.leave_requests;
CREATE POLICY leave_insert_self ON public.leave_requests
    FOR INSERT TO authenticated
    WITH CHECK (
        user_id = auth.uid()
        AND public.is_active_member()
        AND status = 'menunggu'
    );

DROP POLICY IF EXISTS leave_update_self_pending ON public.leave_requests;
CREATE POLICY leave_update_self_pending ON public.leave_requests
    FOR UPDATE TO authenticated
    USING (user_id = auth.uid() AND status = 'menunggu')
    WITH CHECK (user_id = auth.uid() AND status = 'menunggu');

-- 9.10 Akademi Bhayangkara
DROP POLICY IF EXISTS learning_modules_select ON public.learning_modules;
CREATE POLICY learning_modules_select ON public.learning_modules
    FOR SELECT TO authenticated
    USING (is_published = TRUE OR public.is_pengurus_or_krida());

DROP POLICY IF EXISTS learning_modules_manage ON public.learning_modules;
CREATE POLICY learning_modules_manage ON public.learning_modules
    FOR ALL TO authenticated
    USING (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND krida_id IS NOT NULL
            AND krida_id = public.current_user_krida_id()
        )
    )
    WITH CHECK (
        public.is_pengurus()
        OR (
            public.current_user_role() = 'pemimpin_krida'
            AND krida_id IS NOT NULL
            AND krida_id = public.current_user_krida_id()
        )
    );

DROP POLICY IF EXISTS learning_progress_select ON public.learning_progress;
CREATE POLICY learning_progress_select ON public.learning_progress
    FOR SELECT TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus());

DROP POLICY IF EXISTS learning_progress_write_self ON public.learning_progress;
CREATE POLICY learning_progress_write_self ON public.learning_progress
    FOR INSERT TO authenticated
    WITH CHECK (
        user_id = auth.uid()
        AND (
            is_completed = FALSE
            OR NOT EXISTS (
                SELECT 1 FROM public.quizzes q
                WHERE q.module_id = learning_progress.module_id
                  AND q.is_published = TRUE
            )
        )
    );

DROP POLICY IF EXISTS learning_progress_update_self ON public.learning_progress;
CREATE POLICY learning_progress_update_self ON public.learning_progress
    FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (
        user_id = auth.uid()
        AND (
            is_completed = FALSE
            OR NOT EXISTS (
                SELECT 1 FROM public.quizzes q
                WHERE q.module_id = learning_progress.module_id
                  AND q.is_published = TRUE
            )
        )
    );

DROP POLICY IF EXISTS quizzes_select ON public.quizzes;
CREATE POLICY quizzes_select ON public.quizzes
    FOR SELECT TO authenticated
    USING (is_published = TRUE OR public.is_pengurus_or_krida());

DROP POLICY IF EXISTS quizzes_manage ON public.quizzes;
CREATE POLICY quizzes_manage ON public.quizzes
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

-- Kunci jawaban quiz_questions hanya boleh diakses pengurus
DROP POLICY IF EXISTS quiz_questions_manage_pengurus ON public.quiz_questions;
CREATE POLICY quiz_questions_manage_pengurus ON public.quiz_questions
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

DROP POLICY IF EXISTS quiz_attempts_select ON public.quiz_attempts;
CREATE POLICY quiz_attempts_select ON public.quiz_attempts
    FOR SELECT TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus());

-- 9.11 E-Arsip & Dokumentasi
DROP POLICY IF EXISTS archives_select_policy ON public.archives;
CREATE POLICY archives_select_policy ON public.archives
    FOR SELECT TO authenticated
    USING (
        (visibility = 'publik_anggota' AND public.is_active_member())
        OR (visibility = 'pengurus' AND public.is_pengurus())
        OR (visibility = 'terbatas_pamong' AND public.is_admin_or_pamong())
    );

DROP POLICY IF EXISTS archives_manage_pengurus ON public.archives;
CREATE POLICY archives_manage_pengurus ON public.archives
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

DROP POLICY IF EXISTS media_albums_select ON public.media_albums;
CREATE POLICY media_albums_select ON public.media_albums
    FOR SELECT TO authenticated
    USING (
        (visibility = 'publik_anggota' AND public.is_active_member())
        OR (visibility = 'pengurus' AND public.is_pengurus())
        OR (visibility = 'terbatas_pamong' AND public.is_admin_or_pamong())
    );

DROP POLICY IF EXISTS media_albums_manage ON public.media_albums;
CREATE POLICY media_albums_manage ON public.media_albums
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

DROP POLICY IF EXISTS media_items_select ON public.media_items;
CREATE POLICY media_items_select ON public.media_items
    FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.media_albums ma
            WHERE ma.id = album_id
              AND (
                  (ma.visibility = 'publik_anggota' AND public.is_active_member())
                  OR (ma.visibility = 'pengurus' AND public.is_pengurus())
                  OR (ma.visibility = 'terbatas_pamong' AND public.is_admin_or_pamong())
              )
        )
    );

DROP POLICY IF EXISTS media_items_manage ON public.media_items;
CREATE POLICY media_items_manage ON public.media_items
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

-- 9.12 Aspirasi Anggota
DROP POLICY IF EXISTS aspirations_select_policy ON public.aspirations;
CREATE POLICY aspirations_select_policy ON public.aspirations
    FOR SELECT TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus());

DROP POLICY IF EXISTS aspirations_insert_self ON public.aspirations;
CREATE POLICY aspirations_insert_self ON public.aspirations
    FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid() AND status = 'terkirim');

DROP POLICY IF EXISTS aspirations_update_pengurus ON public.aspirations;
CREATE POLICY aspirations_update_pengurus ON public.aspirations
    FOR UPDATE TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

DROP POLICY IF EXISTS aspiration_updates_select ON public.aspiration_updates;
CREATE POLICY aspiration_updates_select ON public.aspiration_updates
    FOR SELECT TO authenticated
    USING (
        public.is_pengurus()
        OR EXISTS (
            SELECT 1 FROM public.aspirations a
            WHERE a.id = aspiration_id AND a.user_id = auth.uid()
        )
    );

DROP POLICY IF EXISTS aspiration_updates_insert_pengurus ON public.aspiration_updates;
CREATE POLICY aspiration_updates_insert_pengurus ON public.aspiration_updates
    FOR INSERT TO authenticated
    WITH CHECK (public.is_pengurus());

-- 9.13 Notifikasi
DROP POLICY IF EXISTS notifications_select_self ON public.notifications;
CREATE POLICY notifications_select_self ON public.notifications
    FOR SELECT TO authenticated
    USING (user_id = auth.uid());

DROP POLICY IF EXISTS notifications_update_self ON public.notifications;
CREATE POLICY notifications_update_self ON public.notifications
    FOR UPDATE TO authenticated
    USING (user_id = auth.uid())
    WITH CHECK (user_id = auth.uid());

DROP POLICY IF EXISTS notifications_insert_pengurus ON public.notifications;
CREATE POLICY notifications_insert_pengurus ON public.notifications
    FOR INSERT TO authenticated
    WITH CHECK (public.is_pengurus());

-- 9.14 Saka Point & Badges (Penulisan transaksi hanya melalui RPC / service_role)
DROP POLICY IF EXISTS point_tx_select_policy ON public.point_transactions;
CREATE POLICY point_tx_select_policy ON public.point_transactions
    FOR SELECT TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus());

DROP POLICY IF EXISTS badges_select_auth ON public.badges;
CREATE POLICY badges_select_auth ON public.badges
    FOR SELECT TO authenticated USING (TRUE);

DROP POLICY IF EXISTS badges_manage_admin ON public.badges;
CREATE POLICY badges_manage_admin ON public.badges
    FOR ALL TO authenticated
    USING (public.is_admin_or_pamong())
    WITH CHECK (public.is_admin_or_pamong());

DROP POLICY IF EXISTS member_badges_select_policy ON public.member_badges;
CREATE POLICY member_badges_select_policy ON public.member_badges
    FOR SELECT TO authenticated
    USING (user_id = auth.uid() OR public.is_pengurus());

DROP POLICY IF EXISTS member_badges_manage_admin ON public.member_badges;
CREATE POLICY member_badges_manage_admin ON public.member_badges
    FOR ALL TO authenticated
    USING (public.is_pengurus())
    WITH CHECK (public.is_pengurus());

-- 9.15 Audit Logs (Append-only; hanya Super Admin & Pamong yang dapat membaca)
DROP POLICY IF EXISTS audit_logs_select_admin ON public.audit_logs;
CREATE POLICY audit_logs_select_admin ON public.audit_logs
    FOR SELECT TO authenticated
    USING (public.is_admin_or_pamong());

-- =============================================================================
-- 10. SUPABASE STORAGE BUCKETS & POLICIES
-- =============================================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit)
VALUES
    ('avatars', 'avatars', FALSE, 2097152),             -- 2 MB (privat, gunakan signed URL)
    ('leave-attachments', 'leave-attachments', FALSE, 5242880), -- 5 MB
    ('learning-materials', 'learning-materials', FALSE, 26214400), -- 25 MB
    ('archives', 'archives', FALSE, 26214400),          -- 25 MB
    ('documentation-media', 'documentation-media', FALSE, 52428800), -- 50 MB
    ('badges-icons', 'badges-icons', TRUE, 1048576)     -- 1 MB (aset non-pribadi)
ON CONFLICT (id) DO NOTHING;

-- Storage: Avatars (struktur path: <user_id>/<filename>)
DROP POLICY IF EXISTS avatars_select_policy ON storage.objects;
CREATE POLICY avatars_select_policy ON storage.objects
    FOR SELECT TO authenticated
    USING (
        bucket_id = 'avatars'
        AND (
            (storage.foldername(name))[1] = auth.uid()::TEXT
            OR public.is_pengurus()
            OR (
                public.current_user_role() = 'pemimpin_krida'
                AND EXISTS (
                    SELECT 1 FROM public.profiles p
                    WHERE p.id::TEXT = (storage.foldername(name))[1]
                      AND p.krida_id IS NOT NULL
                      AND p.krida_id = public.current_user_krida_id()
                )
            )
        )
    );

DROP POLICY IF EXISTS avatars_write_self ON storage.objects;
CREATE POLICY avatars_write_self ON storage.objects
    FOR INSERT TO authenticated
    WITH CHECK (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::TEXT
    );

DROP POLICY IF EXISTS avatars_update_self ON storage.objects;
CREATE POLICY avatars_update_self ON storage.objects
    FOR UPDATE TO authenticated
    USING (
        bucket_id = 'avatars'
        AND (storage.foldername(name))[1] = auth.uid()::TEXT
    );

DROP POLICY IF EXISTS avatars_delete_self ON storage.objects;
CREATE POLICY avatars_delete_self ON storage.objects
    FOR DELETE TO authenticated
    USING (
        bucket_id = 'avatars'
        AND (
            (storage.foldername(name))[1] = auth.uid()::TEXT
            OR public.current_user_role() = 'super_admin'
        )
    );

-- Storage: Leave Attachments (struktur path: <user_id>/<filename>)
DROP POLICY IF EXISTS leave_att_select_policy ON storage.objects;
CREATE POLICY leave_att_select_policy ON storage.objects
    FOR SELECT TO authenticated
    USING (
        bucket_id = 'leave-attachments'
        AND (
            (storage.foldername(name))[1] = auth.uid()::TEXT
            OR public.is_pengurus()
            OR (
                public.current_user_role() = 'pemimpin_krida'
                AND EXISTS (
                    SELECT 1 FROM public.profiles p
                    WHERE p.id::TEXT = (storage.foldername(name))[1]
                      AND p.krida_id IS NOT NULL
                      AND p.krida_id = public.current_user_krida_id()
                )
            )
        )
    );

DROP POLICY IF EXISTS leave_att_insert_self ON storage.objects;
CREATE POLICY leave_att_insert_self ON storage.objects
    FOR INSERT TO authenticated
    WITH CHECK (
        bucket_id = 'leave-attachments'
        AND (storage.foldername(name))[1] = auth.uid()::TEXT
    );

-- Storage: Learning Materials
DROP POLICY IF EXISTS learning_mat_select ON storage.objects;
CREATE POLICY learning_mat_select ON storage.objects
    FOR SELECT TO authenticated
    USING (bucket_id = 'learning-materials' AND public.is_active_member());

DROP POLICY IF EXISTS learning_mat_manage ON storage.objects;
CREATE POLICY learning_mat_manage ON storage.objects
    FOR ALL TO authenticated
    USING (bucket_id = 'learning-materials' AND public.is_pengurus_or_krida())
    WITH CHECK (bucket_id = 'learning-materials' AND public.is_pengurus_or_krida());

-- Storage: Archives (E-Arsip Dokumen)
DROP POLICY IF EXISTS archives_obj_select ON storage.objects;
CREATE POLICY archives_obj_select ON storage.objects
    FOR SELECT TO authenticated
    USING (
        bucket_id = 'archives'
        AND EXISTS (
            SELECT 1 FROM public.archives a
            WHERE a.file_path = name
              AND (
                  (a.visibility = 'publik_anggota' AND public.is_active_member())
                  OR (a.visibility = 'pengurus' AND public.is_pengurus())
                  OR (a.visibility = 'terbatas_pamong' AND public.is_admin_or_pamong())
              )
        )
    );

DROP POLICY IF EXISTS archives_obj_manage ON storage.objects;
CREATE POLICY archives_obj_manage ON storage.objects
    FOR ALL TO authenticated
    USING (bucket_id = 'archives' AND public.is_pengurus())
    WITH CHECK (bucket_id = 'archives' AND public.is_pengurus());

-- Storage: Documentation Media
DROP POLICY IF EXISTS doc_media_select ON storage.objects;
CREATE POLICY doc_media_select ON storage.objects
    FOR SELECT TO authenticated
    USING (
        bucket_id = 'documentation-media'
        AND (
            public.is_admin_or_pamong()
            OR EXISTS (
                SELECT 1
                FROM public.media_items mi
                JOIN public.media_albums ma ON ma.id = mi.album_id
                WHERE mi.file_path = name
                  AND (
                      (ma.visibility = 'publik_anggota' AND public.is_active_member())
                      OR (ma.visibility = 'pengurus' AND public.is_pengurus())
                  )
            )
            OR EXISTS (
                SELECT 1
                FROM public.media_albums ma
                WHERE ma.cover_path = name
                  AND (
                      (ma.visibility = 'publik_anggota' AND public.is_active_member())
                      OR (ma.visibility = 'pengurus' AND public.is_pengurus())
                  )
            )
        )
    );

DROP POLICY IF EXISTS doc_media_manage ON storage.objects;
CREATE POLICY doc_media_manage ON storage.objects
    FOR ALL TO authenticated
    USING (bucket_id = 'documentation-media' AND public.is_pengurus())
    WITH CHECK (bucket_id = 'documentation-media' AND public.is_pengurus());

-- =============================================================================
-- 11. SEED DATA AWAL (KRIDA & BADGE CONTOH)
-- =============================================================================
INSERT INTO public.krida (code, name, description)
VALUES
    ('TIBMAS', 'Krida Ketertiban Masyarakat', 'Pembinaan pengetahuan dan keterampilan di bidang keamanan serta ketertiban masyarakat.'),
    ('LANTAS', 'Krida Lalu Lintas', 'Pembinaan keselamatan, etika, dan pengetahuan dasar peraturan lalu lintas.'),
    ('P2B',    'Krida Pencegahan dan Penanggulangan Bencana', 'Pembinaan kesiapsiagaan dan pertolongan pertama pada situasi darurat serta bencana.'),
    ('TPTKP',  'Krida Tindakan Pertama Tempat Kejadian Perkara', 'Pembinaan dasar pengamanan awal dan prosedur pelaporan di tempat kejadian perkara.')
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.badges (code, name, description, min_points, criteria_description)
VALUES
    ('ANGGOTA_BARU',    'Langkah Pertama',     'Apresiasi telah bergabung dan terverifikasi sebagai anggota aktif.', 0,   'Verifikasi akun anggota selesai.'),
    ('PEMBELAJAR_AKTIF','Pembelajar Bhayangkara','Menyelesaikan pembelajaran dan evaluasi di Akademi Bhayangkara.',  50,  'Minimal 50 Saka Point dari partisipasi & kuis.'),
    ('DISIPLIN_HADIR',  'Disiplin Presensi',   'Menunjukkan konsistensi kehadiran pada latihan rutin dan kegiatan.', 100, 'Minimal 100 Saka Point terverifikasi.'),
    ('TELADAN_SAKA',    'Teladan Kontribusi',  'Apresiasi atas partisipasi aktif dan kontribusi positif bagi organisasi.', 250, 'Minimal 250 Saka Point terverifikasi.')
ON CONFLICT (code) DO NOTHING;

COMMIT;

-- =============================================================================
-- CATATAN BOOTSTRAP SUPER ADMIN PERTAMA (Jalankan manual setelah signup di Auth)
-- =============================================================================
-- UPDATE public.profiles
-- SET role = 'super_admin',
--     status = 'aktif',
--     nomor_anggota = 'SB-KBY-ADMIN-0001',
--     verified_at = now()
-- WHERE email = 'email_super_admin@domain.id';
