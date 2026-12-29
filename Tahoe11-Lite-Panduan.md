# Tahoe11 Lite Builder v1.0 — Panduan

Windows 11 ramping (gaya Windows XLite) dengan tampilan kaca ala macOS Tahoe:
wallpaper liquid-glass, animasi halus, suara orisinil, Dock di bawah layar,
aplikasi kamera gaya Photo Booth, pemutar video, dan layar kunci/boot-style
bergambar tetes kaca di atas danau pegunungan.

Semua aset visual & suara di paket ini **dibuat orisinil** (bukan wallpaper,
logo, ikon, atau suara Apple). Tampilannya terinspirasi, bukan salinan.

---

## Kenapa tidak ada file ISO 1 GB yang siap unduh di sini?

Dua alasan jujur:

1. **Lisensi.** ISO Windows 11 berisi perangkat lunak Microsoft. Menyebarkan
   ISO Windows hasil modifikasi tidak diperbolehkan. Yang legal: Anda mengunduh
   ISO **resmi dari Microsoft**, lalu alat ini memangkas & menghiasnya **di PC
   Anda sendiri**. Hasil ISO-nya untuk dipakai sendiri.
2. **Ukuran 1 GB tidak realistis.** Windows 11 yang masih bisa install, punya
   driver dasar, codec kamera/video, Microsoft Store, Defender, dan Windows
   Update tidak muat di 1 GB — bahkan build XLite paling ekstrem pun beberapa
   GB. Memaksa 1 GB berarti membuang hal yang membuat Windows bisa dipakai.

Ukuran realistis hasil builder ini (kompresi ESD maksimum, satu edisi saja):

| Profil | Perkiraan ukuran ISO hasil | Catatan |
|---|---|---|
| **Lite** (disarankan) | **±3,5 – 4,5 GB** | Store, Defender, Update, Kamera, codec, Xbox tetap ada |
| **Extreme** | **±3,0 – 3,8 GB** | Lebih kecil, tapi Xbox/OneDrive/Kamera bawaan dll. ikut hilang |

Angka pastinya tergantung ISO sumber (versi & edisi) yang Anda pakai.

---

## Isi paket

| File | Fungsi |
|---|---|
| `1-Buat-ISO-Tahoe11-Lite.bat` | **Builder ISO** — dari ISO resmi Anda jadi ISO Tahoe11 Lite |
| `2-Terapkan-di-Windows-Sekarang.bat` | Terapkan tema + debloat **tanpa install ulang** |
| `3-Kembalikan-Tampilan.bat` | Kembalikan tampilan bawaan Windows |
| `apps\TahoeCamera.html` | Kamera gaya Photo Booth (filter, timer, cermin) |
| `apps\TahoePlayer.html` | Pemutar video (playlist, PiP, layar penuh) |
| `assets\wallpapers\` | 3 wallpaper 3840×2160 + gambar layar kunci |
| `assets\sounds\` | Suara startup/notifikasi/error/kamera/sampah/klik (orisinil) |
| `scripts\Dock.ps1` | Dock kaca bawah layar dengan animasi membesar saat hover |
| `autounattend.xml` | Jawaban otomatis install (id-ID, zona SE Asia) |
| `tools\BACA-oscdimg.txt` | Cara mendapatkan oscdimg.exe resmi (Windows ADK) |

---

## Cara A — Buat ISO Tahoe11 Lite (install bersih)

### Yang dibutuhkan

- PC Windows 10/11, hak **Administrator**, ruang kosong **±25 GB** selama proses.
- **ISO Windows 11 resmi** dari Microsoft: buka microsoft.com → cari
  "Download Windows 11" → *Download Windows 11 Disk Image (ISO)*.
  Pilih edisi sesuai lisensi Anda (Home/Pro). Gratis mengunduhnya; aktivasi
  memakai lisensi Anda sendiri.
- **oscdimg.exe** dari Windows ADK (gratis, pasang hanya *Deployment Tools*) —
  lihat `tools\BACA-oscdimg.txt`. Tanpa ini builder tetap menyiapkan folder
  ISO jadi, tapi belum bisa membungkusnya jadi file `.iso`.

### Langkah

1. Ekstrak ZIP ini ke folder biasa, misalnya `D:\Tahoe11-Lite-Builder`
   (hindari folder dengan nama sangat panjang).
2. Klik kanan **`1-Buat-ISO-Tahoe11-Lite.bat`** → *Run as administrator*.
3. Pilih file ISO resmi Anda (jendela pemilih file muncul).
4. Pilih profil **Lite** atau **Extreme** (lihat tabel di bawah).
5. Pilih tampilan awal **Gelap** atau **Cerah**.
6. Pilih **satu edisi** dari daftar (mis. Windows 11 Pro). Edisi lain dibuang —
   ini penghemat ukuran terbesar.
7. Tunggu prosesnya (mount → hapus bloatware → suntik tema → kompresi ESD →
   bungkus ISO). Di PC biasa sekitar 20–60 menit. Log tersimpan di `logs\`.
8. Hasilnya `Tahoe11-Lite-Lite-YYYYMMDD.iso` di folder paket ini, lengkap
   dengan perbandingan ukuran sebelum/sesudah.

Builder **tidak pernah mengubah atau menghapus ISO asli Anda**.

### Yang dilakukan builder

- Membuang semua edisi kecuali yang dipilih, kompresi **ESD recovery**.
- Menghapus bloatware offline (daftar di bawah), satu per satu dicatat di log;
  paket yang tidak ada dilewati, tidak menggagalkan proses.
- Mematikan iklan/saran/tips, Copilot, Widgets, Search highlights, consumer
  features; telemetri disetel dasar (basic).
- Menyuntik wallpaper, layar kunci, suara, Dock, Tahoe Kamera, Tahoe Player
  ke `C:\Tahoe11`, dan menerapkannya otomatis pada login pertama.
- Taskbar di tengah, transparansi kaca nyala, animasi nyala & halus, aksen biru.
- `autounattend.xml`: bahasa Indonesia (id-ID), zona waktu *SE Asia Standard
  Time*, melewati layar privasi/OOBE yang aman dilewati. **Tidak ada** product
  key, **tidak ada** kata sandi bawaan, **tidak ada** bypass aktivasi/TPM —
  akun pengguna Anda buat sendiri saat OOBE. Catatan: bila ISO sumber Anda
  berbahasa Inggris, tampilan Setup tetap Inggris sampai paket bahasa
  Indonesia dipasang dari Pengaturan.

### Profil Lite vs Extreme

| | Lite (disarankan) | Extreme |
|---|---|---|
| Dihapus | Copilot, Teams/Chat konsumen, Clipchamp, Solitaire & game kasual, News, Weather, Widgets, Office Hub, aplikasi sponsor (Spotify/Disney/dll.), Get Help/Get Started, People, Maps, Movies & TV, Your Phone, Quick Assist, Family, To Do, Power Automate, Outlook baru, Dev Home, Journal, Whiteboard, Bing Search | Semua di Lite **plus** Xbox & Gaming Services, OneDrive, Skype, Feedback Hub, Alarms, Sound Recorder, **Kamera bawaan**, Sticky Notes, Paint, Snipping Tool, Windows Terminal |
| Tetap ada | Microsoft Store, Defender, Windows Update, Kamera, codec media, Xbox, OneDrive, Paint, Snipping, Terminal | Store, Defender, Update, codec media (Kamera diganti Tahoe Kamera) |
| Risiko | Rendah | Sedang — sebagian fitur/game bisa rusak; hanya bila paham |

### Buat USB bootable & install

1. **Backup data penting dulu.** Install bersih menghapus isi partisi tujuan.
2. Buat USB bootable dengan **Rufus** (pilih ISO hasil builder, skema GPT/UEFI
   untuk PC modern) atau **Ventoy** (salin ISO ke USB Ventoy).
3. Boot dari USB, install seperti biasa. Siapkan driver dari situs produsen
   laptop/PC Anda bila ada perangkat yang belum dikenali.
4. Aktivasi dengan lisensi Windows Anda sendiri (key OEM/digital/retail).

### Soal "bootscreen ala macOS"

Logo boot UEFI/Windows **tidak bisa diganti secara aman** — Secure Boot
memverifikasi rantai boot, dan mengutak-atik bootmgr/winload berisiko membuat
PC tidak bisa menyala serta melanggar integritas sistem. Paket ini memberi
pengganti legal terdekat:

- **Gambar layar kunci & login** bergaya kaca gelap dengan tanda tetes orisinil
  (tanpa logo Apple), terpasang otomatis.
- **Suara startup** chime lembut orisinil saat login.
- Wallpaper & Dock yang langsung tampil pada login pertama.

Di Windows **Home**, gambar layar kunci otomatis kadang diabaikan (fitur resmi
PersonalizationCSP hanya untuk Pro/Education/Enterprise). Atur manual:
Pengaturan → Personalisasi → Layar kunci → Gambar → pilih
`C:\Tahoe11\assets\wallpapers\Tahoe11-LayarKunci.jpg`.

---

## Cara B — Tanpa install ulang (Windows yang sekarang)

1. Klik kanan **`2-Terapkan-di-Windows-Sekarang.bat`** → *Run as administrator*.
2. Dibuatkan **restore point** "Sebelum Tahoe11 Lite" dulu.
3. Pilih Gelap/Cerah → wallpaper, suara, taskbar tengah, transparansi, animasi,
   shortcut Dock/Kamera/Player terpasang; iklan/saran & Copilot dimatikan.
4. Ditanya mau **debloat** atau tidak (daftar Lite). Aplikasi yang terhapus
   bisa dipasang lagi dari Microsoft Store.
5. Dock dinyalakan. **Klik kanan Dock** untuk autostart saat login / menutup.

**Mengembalikan:** jalankan `3-Kembalikan-Tampilan.bat`. Wallpaper, suara,
Widgets, dan shortcut dikembalikan. Aplikasi yang sudah terhapus saat debloat
tidak otomatis kembali — pasang dari Store atau pulihkan restore point.

---

## Tahoe Kamera & Tahoe Player

Keduanya file HTML tunggal, **offline**, tanpa unduhan/CDN. Dibuka sebagai
jendela aplikasi lewat Microsoft Edge (`--app`) dari shortcut Desktop.

- **Tahoe Kamera:** pratinjau langsung, filter (Normal/Vivid/Mono/Hangat/
  Sejuk/Lembut/Vignette), timer 3/5 detik, cermin, pilih kamera, simpan PNG.
  Bila kamera tidak menyala: izinkan akses kamera di browser dan cek
  Pengaturan → Privasi & keamanan → Kamera.
- **Tahoe Player:** tarik-lepas banyak video, playlist, putar/jeda, geser,
  suara, kecepatan 0,5–2×, layar penuh, Picture-in-Picture, pintasan keyboard
  (Spasi, ←/→, ↑/↓, F, N/P). Dukungan codec tergantung Windows/Edge — MP4/WebM
  paling lancar; MKV/AVI belum tentu bisa diputar.

---

## Masalah umum

| Gejala | Solusi |
|---|---|
| "oscdimg.exe tidak ditemukan" | Pasang Windows ADK (*Deployment Tools* saja) atau salin oscdimg.exe ke `tools\`, lalu jalankan builder lagi. Folder jadi ada di `work\iso`. |
| Mount DISM macet / folder `work` tidak bisa dihapus | Buka CMD sebagai Admin: `dism /Cleanup-Mountpoints`, restart bila perlu, lalu hapus `work`. |
| SmartScreen memperingatkan file .bat | Wajar untuk skrip unduhan: *More info → Run anyway*, setelah memastikan file ini dari paket Tahoe11 Lite. |
| Execution policy | Sudah ditangani .bat (`-ExecutionPolicy Bypass` hanya untuk skrip ini). |
| Ruang disk kurang | Builder butuh ±25 GB kosong selama proses; kosongkan atau pindah folder ke drive lain. |
| Wallpaper/suara belum berubah | Sign out lalu sign in sekali. |
| Layar kunci tidak berubah (Home) | Atur manual seperti di bagian bootscreen di atas. |
| Kamera hitam/ditolak | Izinkan kamera untuk Edge + cek Privasi & keamanan → Kamera; tutup aplikasi lain yang memakai kamera. |
| Video MKV tidak jalan | Codec tidak tersedia di Edge/Windows Anda; ubah ke MP4 atau pakai pemutar lain untuk file itu. |

---

## Batasan yang perlu diketahui

- Builder ini **belum diuji di PC Anda** — jalankan, dan bila gagal kirim file
  log terbaru di folder `logs\` + tangkapan layar pesannya.
- Hasil ISO untuk **pemakaian sendiri** dari ISO resmi Anda; jangan disebarkan.
- Profil Extreme bisa mematikan Xbox/OneDrive/fitur tertentu — pilih Lite
  kecuali Anda memang menginginkannya.
- Logo boot asli tidak diganti (Secure Boot); yang diganti layar kunci/login,
  suara startup, wallpaper, dan tampilan desktop.
