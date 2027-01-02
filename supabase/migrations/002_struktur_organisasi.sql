
-- 002_struktur_organisasi.sql
-- Struktur organisasi editable oleh Super Admin melalui aplikasi.
CREATE TABLE IF NOT EXISTS public.organizational_structure (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    section     TEXT NOT NULL,              -- Pamong / Ketua Saka / Dewan Saka / Pemimpin Krida
    name        TEXT NOT NULL,              -- nama orang
    position    TEXT NOT NULL,              -- jabatan spesifik
    order_index INT NOT NULL DEFAULT 0,
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    updated_by  UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.organizational_structure ENABLE ROW LEVEL SECURITY;

-- Semua anggota aktif boleh melihat struktur
DROP POLICY IF EXISTS struktur_select ON public.organizational_structure;
CREATE POLICY struktur_select ON public.organizational_structure
    FOR SELECT TO authenticated USING (TRUE);

-- Hanya super admin yang boleh mengubah
DROP POLICY IF EXISTS struktur_admin ON public.organizational_structure;
CREATE POLICY struktur_admin ON public.organizational_structure
    FOR ALL TO authenticated
    USING (public.current_user_role() = 'super_admin')
    WITH CHECK (public.current_user_role() = 'super_admin');

-- Seed data awal
INSERT INTO public.organizational_structure (section, name, position, order_index) VALUES
    ('Pamong', 'Kak Warno', 'Pamong Saka', 1),
    ('Ketua Saka', 'Tasya Anggraeni', 'Ketua Saka', 1),
    ('Dewan Saka', 'Mayta Putri Kartika', 'Sekretaris', 1),
    ('Dewan Saka', 'Dinar Rahmawati', 'Bendahara', 2),
    ('Dewan Saka', 'Muhamad Jundi Al Hafidz', 'Humas', 3),
    ('Pemimpin Krida', '—', 'Krida LANTAS (belum ditetapkan)', 1),
    ('Pemimpin Krida', '—', 'Krida TIBMAS (belum ditetapkan)', 2),
    ('Pemimpin Krida', '—', 'Krida P2B (belum ditetapkan)', 3),
    ('Pemimpin Krida', '—', 'Krida TPTKP (belum ditetapkan)', 4)
ON CONFLICT DO NOTHING;
