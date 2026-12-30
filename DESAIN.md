# Rancangan Gensora + Family 100 — Babak, Tim, Akun, dan Proyektor

Dokumen desain sebelum implementasi. Sumber kebenaran:
`rd family 100.docx` (rundown acara 60 menit, 5 babak) dan
`Rd+bank soal gensora.docx` (bank soal per babak). Keputusan yang
mengunci rancangan ini: **10 kelompok**, akun untuk **Admin**,
**Peserta**, dan **Layar Proyektor**. (Babak 5 semula ditahan;
diaktifkan lewat dokumen revisi `Rd+bank soal gensora (1).docx`.)

## 1. Peran dan akses

| Fitur | Guest/Peserta | Admin | Proyektor |
|---|:-:|:-:|:-:|
| Dashboard: lihat Info/Anon/Kesan | ✓ | ✓ | — |
| Dashboard: kirim Anon/Kesan, ♥/★ | ✓ | ✓ | — |
| Dashboard: Pengaturan visibilitas tab | — | ✓ | — |
| Dashboard: edit Rundown, hapus Anon/Kesan, reset data | — | ✓ | — |
| Game: main single-player (latihan) | ✓ | ✓ | — |
| Game: mode tim per babak (Babak 1–4) | ✓ | ✓ | — |
| Game: Panel Admin (kelola soal, nama tim, reset progres) | — | ✓ | — |
| Layar Proyektor (papan skor + soal berjalan) | — | ✓ | ✓ |
| Ubah data soal/tim/skor di Supabase | — | ✓ (UI) | — |

- Default membuka aplikasi = **Peserta** (tanpa login pun bisa melihat & bermain).
- Login memakai tabel `app_accounts` di Supabase (berlaku di semua perangkat):
  `admin` / `admin123` (Admin), `proyektor` / `proyektor123` (Proyektor),
  `peserta` / `peserta123` (Peserta). Password diverifikasi sebagai
  SHA-256(`salt:password`) di client; sesi disimpan di `localStorage`.
- Bila database belum siap (schema belum dijalankan / jaringan putus),
  fallback lokal dipertahankan: di dashboard, `admin`/`admin123` tetap
  bisa masuk sebagai Admin; di game, login admin lokal lama tetap jalan.
- Mode Admin/Peserta lama yang murni saklar perangkat digantikan sesi akun ini.

## 2. Skema database tambahan (`schema-game.sql`)

Schema v1 (`schema.sql`) ditambah — semua idempotent, aman dijalankan ulang,
termasuk **GRANT untuk role `anon`/`authenticated`** pada tabel v1
(tanpa grant, query anon kena 401 permission denied):

- `app_accounts` (id, username unique, display_name, role, salt, pass_hash)
  — seed 3 akun di atas.
- `game_questions` (id, babak 1–5, question, answers jsonb
  `[{text,points}]`, sort) — Babak 1–4 dimuat dari sini; set Fast Money
  Babak 5 disimpan di `bank-soal.json` kunci `"5"` (sets A/B/C +
  tiebreak), bukan sebagai pool soal biasa.
- `game_teams` (id, name, sort) — seed **10 kelompok**: Kelompok 1–10.
- `game_state` (id=1: babak, question_text, revealed jsonb
  `[{text,points}]`, scores jsonb `{teamId: total}`, phase) — dikirim
  game setiap kejadian skor/jawaban, dibaca layar proyektor (polling 5 detik).

Seed soal/tim dari frontend saat pertama tersambung dan tabel kosong:
soal dari `family100/bank-soal.json` (hasil konversi dokumen bank soal:
Babak 1 = 8, Babak 2 = 10, Babak 3 = 10, Babak 4 = 8 soal), tim dari
10 kelompok bawaan. Total poin soal dibiarkan apa adanya dari dokumen
(termasuk Babak 1 soal ke-6 = 85, Babak 3 soal ke-3 = 110 & ke-5 = 75,
Babak 4 soal ke-1 = 90) — admin bisa memperbaikinya di Panel Admin.

## 3. Mode permainan (Babak 1–5)

Sumber aturan: `rd family 100.docx`. Adaptasi digital satu perangkat +
proyektor (MC mengoperasikan game, tim menjawab lewat perangkat yang sama):

- **Babak 1 — Pemanasan (serentak offline)**: kedelapan soal dimainkan.
  Layar hanya menampilkan soal (tanpa nama grup, tanpa kotak isian,
  tanpa Hint); semua grup menulis jawaban di papan fisik masing-masing.
  Operator menekan **Tampilkan Jawaban** (jawaban langsung tersimpan ke
  `game_state` untuk proyektor), lalu mengisi **satu kotak isian grup
  yang salah** — satu baris per grup, format `Grup [4] − [20]` — supaya
  pengurangan poin pas per jawaban yang salah. Grup yang tidak tertulis
  salah mendapat **poin penuh soal itu**; grup yang tertulis salah
  mendapat poin soal dikurangi angka pengurangannya (cth. soal 100
  poin, isi 24 → +76, jadi jaraknya dari grup benar tepat 24).
  Setelah soal ke-8 tampil
  klasemen semua grup urut tertinggi, lalu kembali ke menu utama
  dengan skor terbawa ke babak berikutnya. Tombol babak yang sudah
  selesai meredup/nonaktif sampai satu siklus babak selesai (baru
  bisa diulang). Pilihan babak otomatis menunjuk babak yang belum
  selesai pertama (pertama main Babak 1; setelah Babak 1 selesai
  pindah ke Babak 2) dan tetap bisa diganti manual lewat pill.
  Tiap babak selesai dicatat ke `game_history`
  (riwayat database, bisa dihapus dari Panel Pengaturan).
- **Babak 2 — Adu Survei**: bergiliran, **1 grup mendapat 1 soal**.
  Di panel mulai operator menekan **ACAK** untuk membagikan nomor soal
  1–10 secara unik ke Grup 1–10 (hasil undian ditampilkan), lalu
  permainan dimulai dari Grup 1 sesuai nomornya, dst. Operator
  mengetik tebakan grup yang giliran: jawaban cocok dengan daftar
  survei terbuka dan menambah poin jawaban itu ke grup tersebut;
  jawaban sudah ditemukan/sama tidak kena strike; 3 tebakan salah
  mengakhiri giliran grup itu. Soal tampil di proyektor dengan papan
  tertutup sampai ada jawaban benar.
- **Babak 3 — Rebutan Poin**: tombol buzzer 10 tim. Tim tercepat (diketuk
  operator/MC) menjawab lewat kotak isian: benar = poin dan soal selesai;
  salah = strike tim itu dan tim lain boleh merebut (tim salah terkunci
  untuk soal ini). 5 pertanyaan.
- **Babak 4 — Semua Ikut Main**: rotasi tim per soal; dalam satu tim,
  jawaban bergiliran per anggota (Anggota ke-1, ke-2, …). Jawaban duplikat
  (sudah terbuka / sudah pernah salah ditebak tim itu) hanya diingatkan,
  tanpa strike. Salah baru = strike tim.
- **Babak 5 — Grand Final: Fast Money** (aktif sejak dokumen revisi):
  2 grup skor tertinggi (default dropdown, bisa diganti operator),
  masing-masing 2 perwakilan. Pemain 1 menjawab 5 soal set terpilih
  (A utama / B cadangan / C Gen Z), lalu Pemain 2 menjawab 5 soal yang
  sama tanpa mendengar jawaban Pemain 1 bila memungkinkan. Maks. 5
  detik per soal (timer visual + tombol “Waktu Habis”; operator
  mengetik jawaban yang diucapkan pemain). **40 poin per jawaban
  benar unik per grup** — jawaban sama oleh Pemain 2 tidak dihitung
  dua kali; target maksimal 200 per grup, masuk skor kumulatif.
  Papan menampilkan hasil per soal untuk kedua finalis. Seri →
  tie-breaker bergantian dari 10 soal cadangan (poin TB tidak masuk
  skor kumulatif); bila tetap seri, penentu skor kumulatif tertinggi.
  Setelah selesai tampil klasemen akhir dengan pemenang Fast Money.

Skor tim terakumulasi lintas babak di `game_state.scores` dan ditampilkan
proyektor. Mode single-player (latihan, tanpa tim) tetap ada dari menu
Pilih Babak untuk individu.

## 4. Layar Proyektor

Akun `proyektor` (atau Admin) membuka overlay layar penuh: judul babak,
teks pertanyaan berjalan, papan jawaban yang sudah terbuka, papan skor
10 kelompok terurut, dan rundown mini. Read-only; polling `game_state`
tiap 5 detik. Dioperasikan dari perangkat terpisah yang diproyeksikan.

## 5. Urutan implementasi

1. `schema-game.sql` (GRANT + tabel akun/soal/tim/state + seed akun & tim)
2. Dashboard: login akun DB (fallback lokal), item menu Proyektor + overlay proyektor
3. Game: muat bank soal per babak + tim dari Supabase (fallback `bank-soal.json`/lokal),
   pemilih Babak 1–5 di menu Utama
4. Game: mesin tim Babak 1–5 + tulis `game_state` setiap kejadian
5. Panel Admin game: tab per babak untuk kelola soal + nama 10 tim (DB bila
   tersambung, lokal bila tidak), login admin via akun DB
6. Verifikasi browser end-to-end per peran & per babak; bersihkan data uji

## 6. Batasan sadar (v1)

- RLS masih permisif untuk publishable key (papan acara publik); akun di sini
  adalah gerbang tampilan/peran, bukan keamanan kriptografis — proteksi
  sungguhan butuh Supabase Auth penuh, tahap terpisah.
- Buzzer Babak 3 diketik operator di satu perangkat, bukan buzzer fisik/paralel
  dari HP tiap tim (butuh kanal realtime per-tim — bisa menyusul via
  Supabase Realtime).
