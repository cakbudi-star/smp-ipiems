-- SMP IPIEMS Surabaya — skema PPDB aman (Supabase/Postgres)
-- Jalankan SEKALI di Supabase SQL Editor (query baru, jangan ditumpuk).
-- Prinsip: publik hanya bisa MENGIRIM pendaftaran; tidak bisa membaca data pendaftar.
-- Hanya admin terautentikasi (tabel admin_users) yang bisa membaca/mengubah.
-- Dokumen sensitif (KK/akta/ijazah) TIDAK disimpan publik: bucket privat + signed URL.

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  email text primary key,
  created_at timestamptz not null default now()
);
-- Email admin website/PPDB (buat user Auth dengan email yang sama):
insert into public.admin_users(email) values ('cakbudhisant@gmail.com') on conflict do nothing;

create table if not exists public.ppdb_pendaftar (
  id uuid primary key default gen_random_uuid(),
  kode_daftar text unique not null default ('PPDB-' || upper(substr(md5(random()::text),1,8))),
  nama_siswa text not null check (char_length(nama_siswa) between 3 and 120),
  asal_sekolah text,
  nama_wali text not null check (char_length(nama_wali) between 3 and 120),
  no_wa text not null check (no_wa ~ '^[0-9+ -]{9,20}$'),
  email text check (email is null or email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  gelombang text,
  jalur text,
  catatan text check (catatan is null or char_length(catatan) <= 1000),
  status text not null default 'baru' check (status in ('baru','diverifikasi','diterima','cadangan','ditolak')),
  dokumen_path text, -- path di bucket privat ppdb-dokumen, BUKAN url publik
  created_at timestamptz not null default now()
);

alter table public.admin_users enable row level security;
alter table public.ppdb_pendaftar enable row level security;

-- Fungsi cek admin (security definer agar RLS admin_users tidak mengunci)
create or replace function public.is_ppdb_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.admin_users a
    where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email',''))
  );
$$;

-- Publik (anon): hanya INSERT pendaftaran, tidak ada SELECT/UPDATE/DELETE.
drop policy if exists ppdb_insert_publik on public.ppdb_pendaftar;
create policy ppdb_insert_publik on public.ppdb_pendaftar
  for insert to anon, authenticated with check (status = 'baru' and dokumen_path is null);

-- Admin terautentikasi: baca & kelola semua.
drop policy if exists ppdb_admin_all on public.ppdb_pendaftar;
create policy ppdb_admin_all on public.ppdb_pendaftar
  for all to authenticated using (public.is_ppdb_admin()) with check (public.is_ppdb_admin());

-- admin_users: tidak ada akses publik; admin bisa melihat daftar admin.
drop policy if exists admin_users_read on public.admin_users;
create policy admin_users_read on public.admin_users
  for select to authenticated using (public.is_ppdb_admin());

-- Bucket dokumen PRIVAT (tidak publik). Buat juga lewat Dashboard > Storage bila perlu.
insert into storage.buckets (id, name, public)
values ('ppdb-dokumen','ppdb-dokumen', false)
on conflict (id) do update set public = false;

-- Storage: hanya admin yang bisa baca/unggah/hapus dokumen.
-- Pendaftar TIDAK mengunggah dokumen langsung dari form publik;
-- dokumen diserahkan ke sekolah / diunggah admin, diakses via signed URL berumur pendek.
drop policy if exists ppdb_dokumen_admin on storage.objects;
create policy ppdb_dokumen_admin on storage.objects
  for all to authenticated
  using (bucket_id = 'ppdb-dokumen' and public.is_ppdb_admin())
  with check (bucket_id = 'ppdb-dokumen' and public.is_ppdb_admin());

-- Konten website (berita/galeri/teks) online — opsional, menggantikan mode lokal PIN.
create table if not exists public.site_content (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.site_content enable row level security;
drop policy if exists site_content_read on public.site_content;
create policy site_content_read on public.site_content for select to anon, authenticated using (true);
drop policy if exists site_content_admin_write on public.site_content;
create policy site_content_admin_write on public.site_content
  for all to authenticated using (public.is_ppdb_admin()) with check (public.is_ppdb_admin());
insert into public.site_content(id) values ('main') on conflict (id) do nothing;

-- CATATAN KEAMANAN:
-- 1) Jangan pernah menaruh service_role/secret key di front-end; hanya publishable/anon key.
-- 2) Matikan pendaftaran Auth publik (Authentication > Providers > Email > Allow new users = OFF)
--    setelah akun admin dibuat, agar orang asing tidak bisa membuat akun.
-- 3) Uji sebelum klaim aman: kirim pendaftaran sebagai publik (harus berhasil, hanya dapat kode),
--    coba SELECT sebagai anon (harus kosong/ditolak), login admin (harus bisa melihat),
--    login non-admin (harus tidak bisa melihat), buka dokumen tanpa signed URL (harus ditolak).

-- Bucket gambar website (berita/galeri): publik dibaca, hanya admin yang unggah/ubah/hapus.
insert into storage.buckets (id, name, public)
values ('smp-images','smp-images', true)
on conflict (id) do update set public = true;
drop policy if exists smp_images_read on storage.objects;
create policy smp_images_read on storage.objects
  for select to anon, authenticated using (bucket_id = 'smp-images');
drop policy if exists smp_images_admin_write on storage.objects;
create policy smp_images_admin_write on storage.objects
  for insert to authenticated
  with check (bucket_id = 'smp-images' and public.is_ppdb_admin());
drop policy if exists smp_images_admin_update on storage.objects;
create policy smp_images_admin_update on storage.objects
  for update to authenticated
  using (bucket_id = 'smp-images' and public.is_ppdb_admin())
  with check (bucket_id = 'smp-images' and public.is_ppdb_admin());
drop policy if exists smp_images_admin_delete on storage.objects;
create policy smp_images_admin_delete on storage.objects
  for delete to authenticated
  using (bucket_id = 'smp-images' and public.is_ppdb_admin());
