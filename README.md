# Website SMP IPIEMS Surabaya — siap deploy (migrasi dari IDCloudHost)

Paket website statis satu file HTML (`index.html`) + folder `assets/` (foto asli dari web lama
smp-ipiems.sch.id). Siap dipasang di **Vercel / GitHub Pages gratis** untuk domain
**https://smp-ipiems.sch.id/**. Hosting IDCloudHost lama (Basic Pro SGZ28, Rp684.000/thn,
jatuh tempo 13 Agu 2027) dibiarkan sebagai cadangan sampai habis; **matikan auto-renew**-nya.
**Jangan ubah record MX/TXT** domain (email sekolah) saat memindahkan DNS.

## Isi paket
- `index.html` — seluruh website (slider foto utuh, jam/tanggal live WIB, running text pelan,
  menu Profil/Program/Fasilitas/Ekstrakurikuler/Berita/PPDB/Galeri/Kontak, chatbot “Tanya Sekolah”).
- `assets/` — logo, logo akreditasi A, foto kegiatan/ekskul, poster & brosur SPMB (dari web lama).
- `supabase-schema.sql` — skema database + RLS backend PPDB (dijalankan parent/admin).
- `config.js` — tempat mengisi URL + anon key Supabase (kosong = PPDB online belum aktif).
- `vercel.json` — konfigurasi Vercel.
- `smp-ipiems-website.zip` — paket siap unggah.

## Deploy (parent yang menjalankan)
1. Unggah `index.html` + `assets/` ke repo GitHub, hubungkan ke Vercel (atau GitHub Pages).
2. Tambahkan domain `smp-ipiems.sch.id` (+ `www`) di Vercel, arahkan record A/CNAME sesuai petunjuk Vercel.
3. **MX/TXT tidak disentuh.** Verifikasi HTTPS aktif, lalu cek tampilan HP + desktop.

## Admin website — ONLINE (email+password) / fallback Mode Lokal
- Tombol **🔐 Admin Website** di footer.
- Bila `config.js` terisi: login **email+password admin** (akun Auth, email terdaftar di
  tabel `admin_users`: cakbudhisant@gmail.com). Berita/galeri/teks tersimpan online di tabel
  `site_content` id `main` dan tampil untuk semua pengunjung; foto berita/galeri yang diunggah
  masuk bucket publik `smp-images` (hanya admin bisa unggah/ubah/hapus).
- Tab **PPDB** di panel admin: daftar pendaftar dari `ppdb_pendaftar`, ubah status
  (baru/diverifikasi/diterima/cadangan/ditolak), tautan WA wali. Hanya admin login yang bisa melihat.
- Tombol **🚪 Keluar Admin** ada di atas panel dan tab Data.
- Bila `config.js` kosong: fallback **Mode Lokal PIN awal `125125`** (ganti di tab Teks);
  perubahan hanya di browser perangkat itu, PPDB tidak bisa dilihat.
- Ada unduh/pulihkan cadangan JSON dan tombol kembalikan isi awal (tersimpan sesuai mode aktif).

## PPDB/SPMB — keamanan data pendaftar (WAJIB dibaca)
- Formulir PPDB di halaman **tidak menampilkan data pendaftar ke publik** dan **tidak menyimpan
  data sensitif di localStorage**.
- Selama `PPDB_BACKEND` di `index.html` masih kosong, halaman menampilkan status jelas:
  **“Backend PPDB belum terpasang — formulir belum menerima pendaftaran resmi”** dan mengarahkan
  pendaftar ke WhatsApp panitia / datang langsung. Jangan klaim pendaftaran online aman sebelum
  backend terpasang dan diuji.
- Mengaktifkan backend: buat project Supabase → jalankan `supabase-schema.sql` → isi
  `supabaseUrl` + `supabaseAnonKey` di file `config.js` → deploy ulang → uji kirim 1 data.
- RLS: publik (anon) hanya boleh **INSERT** ke `ppdb_pendaftar`; tidak bisa membaca/mengubah/menghapus.
- Admin PPDB melihat data **hanya lewat login email+password admin** di panel website, **bukan** PIN lokal.
- Dokumen sensitif (KK, akta, ijazah) **tidak diunggah ke bucket publik** dan tidak ada tombol unggah
  dokumen di halaman. Serahkan langsung ke sekretariat, atau setelah backend aktif gunakan bucket
  **privat** `ppdb-dokumen` dengan signed URL berjangka pendek khusus admin.

## Data asli yang dipakai (dari web lama & brosur SPMB 2026/2027)
Slogan “Satukan Hati Gapai Prestasi”, visi & 5 misi (brosur), motto, teks Unggul Prestasi &
Iman dan Taqwa, sambutan kepala sekolah (web lama), alamat Jl. Raya Menur No. 125 Surabaya,
telepon (031) 5923769 (poster SPMB; web lama menampilkan (031) 5993014 — **konfirmasi nomor aktif**),
email info@smp-ipiems.sch.id, CP SPMB 0821 4347 3796 / 0815 5971 5080 / 0838 3133 5366,
IG @ipiems_smp, TikTok @smpipiemssby, akreditasi A, gelombang & subsidi SPP, syarat pendaftaran,
8 ekstrakurikuler, jam layanan SPMB 08.00–15.00 WIB setiap hari, foto-foto kegiatan/ekskul asli.

## Placeholder [kurung siku] — perlu data resmi sekolah
- [Nama kepala sekolah] (+ foto)
- [Kelurahan/Kecamatan/Kode Pos], [NPSN sekolah], [tahun berdiri resmi]
- [Nama program unggulan sekolah]
- Fasilitas: [foto lapangan], [perpustakaan], [musholla], [lab komputer], [UKS], [kantin]
- Ekskul: [foto & jadwal futsal], [catur], [Baca Tulis Qur’an]
- PPDB: [tanggal pengumuman & daftar ulang], [rincian biaya resmi]
- Kontak: [jam layanan TU]
- Berita awal: [nama lomba/tanggal/peringkat Paskibra], [keterangan acara Pisah Kenang]

- Akun deploy: GitHub/Vercel cakbudi; database PPDB/admin akun baru cakbudhisant@gmail.com.
