# Cara Pasang Aplikasi Offline Music ke iPhone

Tersedia **2 cara**—pilih **Cara 1 (iOS PWA)** yang paling praktis tanpa kabel, tanpa Sideloadly, tanpa iTunes, dan tidak pernah kedaluwarsa 7 hari!

---

## Cara 1 (Direkomendasikan) — iOS PWA (*Tanpa Kabel, Tanpa Sideloadly, Permanen*)

Versi iOS PWA sudah disiapkan di folder `docs/` dan terhubung ke GitHub Pages repositori Anda.

### 1. Aktifkan GitHub Pages Sekali Saja (di Browser PC / HP)
1. Buka halaman pengaturan Pages repo Anda:
   **https://github.com/samssss1/musicplayer/settings/pages**
   *(Catatan: Jika repo Anda masih **Private** di akun GitHub gratis, ubah dulu ke **Public** lewat `Settings → General → Danger Zone → Change repository visibility → Change to public`, karena GitHub gratis hanya mengaktifkan Pages di repo Public. Kode aplikasi ini 100% aman tanpa rahasia/password apa pun.)*
2. Pada bagian **Build and deployment → Source**:
   - Pilih **Deploy from a branch**, lalu pilih branch **`main`** dan folder **`/docs`**, kemudian klik **Save** *(atau pilih **GitHub Actions**)*.
3. Tunggu sekitar **30–60 detik** sampai link berikut aktif:
   👉 **https://samssss1.github.io/musicplayer/**

### 2. Pasang ke Home Screen iPhone
1. Buka **Safari** di iPhone Anda, lalu kunjungi:
   **https://samssss1.github.io/musicplayer/**
2. Ketuk tombol **Share (`⬆️`)** di bar bawah Safari.
3. Geser ke bawah lalu pilih **Tambah ke Layar Utama (*Add to Home Screen*)** → ketuk **Tambah (*Add*)**.
4. **Selesai!** Ikon **Offline Music** langsung muncul di Home Screen iPhone Anda:
   - Terbuka **layar penuh** tanpa bar Safari (persis aplikasi native).
   - Ketuk **Pilih Lagu dari File iPhone (`+`)** untuk memasukkan banyak lagu (`MP3`, `M4A`, `FLAC`, `WAV`, `OGG`) sekaligus beserta file lirik `.lrc`.
   - Semua lagu tersimpan di database internal iPhone (*IndexedDB*) sehingga **100% tetap jalan saat Mode Pesawat / tanpa kuota**.
   - Mendukung kontrol musik di **Lock Screen & Control Center iPhone**, **Equalizer 5-Pita**, **Sleep Timer**, dan **Lirik Sinkron `.lrc`**.
   - **Permanen** (tidak pernah mati setiap 7 hari).

---

## Cara 2 (Opsional) — Pasang File Native `OfflineMusic-iOS.ipa` via Sideloadly

Jika suatu saat Anda ingin memasang file `OfflineMusic-iOS.ipa` yang sudah terakit di GitHub Actions:
1. Agar `<no devices detected>` di Sideloadly hilang, instal driver USB Apple terlebih dahulu (paling praktis lewat **3uTools** di https://www.3u.com/ → *Install Apple Driver*, atau instal iTunes versi web dari https://sideloadly.io/#download).
2. Colok iPhone dengan kabel data → ketuk **Percayai (Trust)** di layar iPhone.
3. Di **Sideloadly**, pilih `OfflineMusic-iOS.ipa`, masukkan Apple ID, klik **Start**, lalu percayai profil di *Pengaturan → Umum → VPN & Manajemen Perangkat*.
