# Family 100 — Gensora Clone

Clone game kuis survei *Family 100* (com.kuis.family100 di HP)
dibangun ulang sebagai game web satu file, berdasarkan analisis
perilaku aplikasinya (screenshot gameplay + inventaris APK via REA).
**Bukan** salinan kode/aset aslinya, dan bank soalnya **ditulis
sendiri** (tidak menyalin soal dari aplikasi asal).

Perbedaan mekanik dari aslinya (sesuai permintaan):
- **Babak 1 serentak offline**: 8 soal, semua grup menulis di papan
  fisik; layar menampilkan 1 soal. Tombol 👁 di tiap jawaban membuka
  jawaban itu saja, atau tombol *Tampilkan Jawaban* membuka semua —
  setelah semua terbuka, muncul isian terstruktur
  `Grup [nomor] − [pengurangan]` (operator tinggal mengetik angka di
  dalam [ ]; bisa ditambah barisnya — daftar barisnya berada di panel
  tersendiri yang bisa di-scroll, tombol *Tambah* & *Berikutnya*
  selalu terlihat) + tombol *Berikutnya*; grup benar +poin penuh
  soal, grup salah menerima poin soal **dikurangi** angka isian
  (cth. soal 100 poin, isi 24 → grup itu +76). Tanpa kotak isian
  jawaban, tanpa Hint.
- **Babak 2 Adu Survei (bergiliran)**: di panel mulai tombol
  **ACAK** membagikan nomor soal 1–10 ke tiap grup (hasil undian
  tersimpan di perangkat dan tersinkron antar perangkat lewat file
  `b2-assign.json` di bucket storage `instan` — sama untuk Mode
  Admin/non-admin; perangkat lain mengambil undian terbaru otomatis
  (tanpa perubahan skema database); permainan jalan dari Grup 1
  sesuai nomornya. Operator mengetik tebakan grup yang
  giliran — cocok = poin jawaban itu untuk grupnya, 3 salah =
  giliran selesai.
- **Babak 3 Buzzer (semua jawaban dalam satu soal)**: tim tercepat
  menekan buzzer mengendalikan papan soal itu. Tombol buzzer tetap
  terbuka selama soal berjalan (tidak ditutup saat satu grup aktif),
  jadi operator bisa mengetuk grup lain kapan saja untuk pindah
  giliran bila grup aktif tidak bisa menjawab — pindah grup tidak
  mengunci grup sebelumnya. Klik 2x baris grup pada panel **SKOR
  GRUP** samping membuka kotak isian poin manual tepat di samping
  baris itu — operator mengetik angka (mis. `20`) lalu Enter, poin
  langsung bertambah ke grup itu (Esc batal; berlaku juga untuk grup
  yang terkunci; klik 2x tombol grup di buzzer membuka kotak yang
  sama). Di mode biasa pun tiap baris jawaban Babak 3 punya tombol
  👁 di papan operator laptop: klik mata = sahkan jawaban peserta
  itu (terbuka, poinnya masuk tim buzzer aktif — tim buzzer harus
  dipilih dulu), jadi jawaban bisa dibuka satu per satu tanpa
  mengetik. Satu jawaban benar
  membuka jawaban itu saja dan tim yang sama lanjut menjawab sisa
  jawaban — soal baru selesai (dan boleh lanjut ke soal berikutnya)
  setelah **semua jawaban terbuka**, atau semua tim terkunci karena
  jawaban salah (tim yang salah terkunci untuk soal itu; tim lain
  berebut buzzer lagi). Berlaku sama di Mode Admin: klik 👁 tidak
  lagi menutup soal pada jawaban pertama.
- **Babak 4 sama persis dengan Babak 2**: tombol **ACAK** di panel
  mulai membagikan nomor soal (dari bank Babak 4 yang sudah ada)
  ke tiap grup; hasil undian tersimpan di perangkat
  (`gensora-family100-b4assign-v1`) dan tersinkron antar perangkat
  lewat file `b4-assign.json` di bucket storage `instan`.
  Permainan jalan dari Grup 1 sesuai nomornya, bergiliran:
  cocok = poin jawaban itu untuk grupnya (grup yang sama lanjut
  sampai semua jawaban terbuka), 3 salah = giliran selesai.
  Berlaku sama di Mode Admin (klik 👁 / ✗ Salah).
- **Mode Admin (nilai manual)**: toggle di menu utama. Papan di layar
  operator menampilkan semua jawaban sejak awal; peserta menjawab
  lisan, admin klik 👁 pada baris yang paling dekat maksud peserta →
  jawaban itu muncul di projector dan poinnya masuk (Babak 3: pilih
  tim buzzer dulu; Babak 1: klik mata menerbitkan jawaban satu per
  satu lalu panel grup salah). Tombol **✗ Jawaban Salah** bila tidak
  ada yang cocok. Mode biasa (ketikan + toleransi typo) tetap bisa
  dipakai dengan toggle nonaktif.
- **Jawaban ketikan toleran typo**: tukar huruf bersebelahan, huruf
  kurang/lebih, atau salah ketik kecil pada jawaban tetap diterima
  (jarak edit terbatas per panjang kata); kata yang memang berbeda
  tetap ditolak. Berlaku untuk semua babak dengan ketikan.
- **Papan jawaban bisa di-scroll** bila jawaban suatu soal banyak
  (mis. 10 jawaban Babak 2), dan daftar undian Babak 2 di panel mulai
  juga dalam panel scroll tersendiri.
- **Papan skor samping landscape**: di layar lebar tepian kiri-kanan
  panggung menampilkan skor semua grup urut tertinggi→terendah,
  diperbarui real-time. Baris chip skor di dalam panggung dihapus.
- **Babak 5 Grand Final — Fast Money**: 2 grup skor tertinggi
  (bisa diganti di panel mulai), masing-masing 1 perwakilan × 5 soal
  yang sama dari Set A (utama), B (cadangan), atau C (Gen Z).
  Alurnya selalu dimainkan admin (bukan ketikan): soal tampil
  dengan timer diam, admin membacakan soal lalu menekan
  **▶ MULAI TIMER** (10 detik berjalan); peserta menjawab lisan,
  admin memilihkannya — klik 👁 pada baris soal di papan operator
  hanya bila jawaban peserta benar (jawaban utama tetap tertutup di
  papan operator sampai admin menyalakan mata itu; khusus di Mode
  Admin semua jawaban tampil di papan operator seperti babak
  lain). Bila jawaban salah atau peserta tidak menjawab, tidak ada
  tombol khusus: biarkan timer habis, tanda ✗ besar muncul (tanpa
  hitungan strike, sama-sama berarti tidak dapat poin), lalu LANJUT.
  Setelah dinilai, tampilan berhenti dan soal berikutnya hanya
  tampil setelah admin menekan **LANJUT** (timer tidak pernah
  jalan/berputar sendiri). Keadaan Babak 5 (soal, giliran, fase,
  hasil, sisa waktu) tersinkron penuh ke layar utama tiap 1 detik,
  dan klik mata boleh dilakukan admin dari perangkat lain sebelum
  play — sebaliknya play/LANJUT dari layar utama juga diikuti
  perangkat admin (termasuk tanda ✗ saat waktu habis). 40 poin per
  jawaban benar unik per grup (maks. 200). Seri dilanjutkan tie-breaker bergantian
  dengan alur yang sama. Set soal tersimpan di
  `bank-soal.json` kunci `"5"`.
- Tampilan **fullscreen di HP**; di layar lebar (laptop/desktop)
  kotaknya dibatasi lebarnya (persegi, maks 760px) agar tidak
  melebar jauh. Semua ukuran di dalamnya diskalakan per `vmin`
- Huruf acak di bawah **tidak** dibuat — diganti **kotak isian**:
  ketik jawaban lalu tekan **Jawab** (atau Enter)
- Jawaban benar → terbuka di papan jawaban atas + poin survei
- Jawaban salah → tanda ✗ besar ala acara TV + strike
  (3 strike = ronde selesai, sisa jawaban dibuka)
- Tombol **Hint** membuka satu huruf jawaban teratas (−10 skor)
- Skor & progres level tersimpan lokal (`localStorage`)

## Halaman Menu

Layar awal adalah menu utama bergaya acara TV: **Mulai Permainan**
(single player seperti sebelumnya), **Multiplayer** (lokal 2 pemain
bergantian di perangkat yang sama — satu soal dimainkan Pemain 1
lalu Pemain 2, skor terpisah, nama & skor multi tersimpan lokal),
**Profil** (pilih avatar + nama, chip profil tampil di pojok kiri
atas saat bermain), **Pengaturan** game (suara nyala/mati, reset
progres), dan **Keluar Game** (kembali ke dashboard Gensora).

## Akun Admin

Tombol **🔒 Admin** di pojok kanan atas membuka login admin.
Akun awal: **admin / admin123** (ganti password-nya di panel admin
setelah masuk pertama kali).

Di dalam Panel Admin (khusus Mode Admin):
- **Kelola Soal** — tambah soal baru, ubah soal, hapus soal
  (pertanyaan + jawaban beserta poin per jawaban; bank soal aktif
  tersimpan di `localStorage` kunci `gensora-family100-pool-v1`)
- **Ganti Password Admin**
- **Reset Skor & Progres**, **Logout Admin**

Perubahan bank soal berlaku setelah panel ditutup (urutan soal
diacak ulang). Peserta biasa tidak melihat panel ini sama sekali.

Catatan: akun ini gerbang lokal per perangkat (hash SHA-256 di
`localStorage`, sesi di `sessionStorage`) — bukan keamanan server.
Siapa pun yang memegang perangkat bisa menghapus data lokal lewat
browser; proteksi sungguhan butuh backend (mis. Supabase Auth).

Folder ini mandiri (punya `supabase-config.js` dan `assets/logo.png`
sendiri) dan adalah satu-satunya yang dideploy ke Netlify
(`publish = "family100"` di `netlify.toml` repo) — dashboard
Gensora di folder induk tidak ikut terdeploy.

Jalankan lokal dari folder ini saja:

```powershell
cd C:\DATA\10-Dokumen\gensora\family100
python -m http.server 8080
```

Lalu buka <http://localhost:8080/>.
