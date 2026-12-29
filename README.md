# Gensora — Dashboard Acara

Dashboard acara yang dibangun dari nol (bukan cloningan PAT 2026):
satu file `index.html` mandiri dengan CSS + JavaScript vanilla,
tanpa build step dan tanpa backend. Semua data tersimpan lokal di
browser (`localStorage`, kunci `gensora-v1`).

## Fitur

- **Info** — kartu hero + statistik, daftar grup (data contoh: 6 grup
  Biru/Pink) dengan popup detail anggota, serta segmen **Rundown**
  (agenda acara; tombol *Ubah* untuk tambah/hapus item)
- **Instan** — tombol kamera di tengah bottom nav membuka kamera
  in-app (`getUserMedia`): ambil foto, pilih dari galeri, galeri
  foto lokal, unduh/hapus foto
- **Anon** — kirim pesan anonim, beri ♥, hapus pesan
- **Kesan** — kirim kesan dengan nama opsional + penilaian bintang,
  favorit ★, hapus
- **Pengaturan** (Mode Admin saja) — hanya Kontrol Visibilitas Fitur
  (toggle Tab Info, Rundown, Tab Anon, Tab Kesan)

## Mode Peserta & Mode Admin

Tampilan dimulai sebagai **Mode Peserta** (default): pengunjung hanya
melihat Info/Rundown, bisa mengirim Anon & Kesan, menyukai/favorit,
dan memakai Instan — tanpa tombol hapus/edit dan tanpa menu
Pengaturan. Beralih ke **Mode Admin** lewat item *Mode Admin* di
menu pil logo (lencana ADMIN muncul di pil logo): Pengaturan,
tombol *Ubah* Rundown, tombol hapus Anon/Kesan, dan *Reset data
contoh* baru tampil. Kembali ke Mode Peserta dari item yang sama.

Mode ini saklar lokal di perangkat (tersimpan di `localStorage`),
bukan login/keamanan server — tidak ada akun dan tidak ada koneksi
server. Data hanya ada di perangkat yang membuka halaman ini.

## Menjalankan lokal

Karena memakai `localStorage` dan kamera (`getUserMedia` butuh
konteks aman), jalankan lewat web server lokal — bukan `file://`:

```powershell
cd C:\DATA\10-Dokumen\gensora
python -m http.server 8080
```

Lalu buka <http://localhost:8080>. Untuk kamera di HP, buka lewat
`https://` (mis. deploy statis) atau `localhost` — `file://` dan
HTTP non-localhost akan ditolak browser untuk akses kamera.

## Supabase

Data bisa disinkronkan ke Supabase (Postgres + Storage) agar tampil
di semua perangkat. Konfigurasi di `supabase-config.js`
(URL + publishable key — kunci ini memang untuk client, keamanan
data diatur RLS di database).

Langkah sekali saja:
1. Buka Supabase Dashboard proyek → **SQL Editor** → New query
2. Tempel seluruh isi `schema.sql` → **Run**
   (membuat tabel `groups`, `rundown`, `anon_messages`, `kesan`,
   `instans`, `app_settings`, kebijakan RLS, dan bucket foto `instan`)
3. Muat ulang halaman Gensora — status di menu pil logo berubah
   menjadi *Tersambung ke Supabase ✓*, grup & rundown contoh
   otomatis terisi bila tabel masih kosong

Sesudah itu: grup/rundown/anon/kesan/instan/settings tersimpan di
database dan dimuat ulang periodik (30 detik). Foto Instan diunggah
ke bucket `instan` (fallback kolom `image_data` bila storage gagal).
Mode Admin/Peserta tetap saklar lokal per perangkat. Selama skema
belum dibuat atau jaringan terputus, aplikasi otomatis memakai
mode lokal `localStorage` dan menu pil logo menampilkan statusnya.

Catatan: kebijakan RLS saat ini bersifat publik (siapa pun
pemegang publishable key bisa baca/tulis lewat API) — cocok untuk
papan acara internal. Mengunci per-akun butuh Supabase Auth, tahap
terpisah bila diperlukan.

## Struktur

```
index.html          # Seluruh UI, CSS, dan logika (satu file)
supabase-config.js  # URL + publishable key Supabase
schema.sql          # Skema database (jalankan sekali di SQL Editor)
assets/logo.png     # Logo Gensora (PNG 2048px, upscale dari JPG sumber 453px)
README.md           # Dokumen ini
```
