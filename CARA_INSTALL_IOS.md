# Cara Pasang Aplikasi ke iPhone (Sekali Pindah Langsung Jadi Aplikasi)

Karena Apple mengunci kompilator iOS (Xcode) hanya di macOS, PC Windows tidak bisa menghasilkan file `.ipa` secara offline sendirian. Supaya kamu **tidak perlu punya Mac** dan **tidak perlu `flutter run`**, proyek ini sudah dilengkapi perakit `.ipa` otomatis di cloud (GitHub Actions macOS) + dukungan penuh **iOS File Sharing**.

---

## Langkah 1 — Dapatkan File `OfflineMusic-iOS.ipa` (Gratis, Tanpa Mac)

1. Buka **https://github.com/new** di browser, buat repositori kosong baru (misalnya `musicplayer` — boleh pilih **Private** atau **Public**, jangan centang *Add a README*).
2. Di folder proyek `D:\musicplayer`, klik dua kali file **`SIAPKAN_IPA_IOS.bat`**.
3. Tempel URL repositori GitHub tadi (contoh: `https://github.com/username/musicplayer.git`), lalu tekan **Enter**.
4. Browser akan otomatis membuka tab **Actions** di GitHub kamu. Tunggu sekitar **3–5 menit** sampai proses **Build iOS IPA (Offline Music)** selesai (centang hijau).
5. Klik hasil build tersebut → di bagian paling bawah (**Artifacts**), klik **`OfflineMusic-iOS-IPA`** → ekstrak ZIP-nya sekali, dan kamu akan mendapatkan **`OfflineMusic-iOS.ipa`**.

---

## Langkah 2 — Pasang `OfflineMusic-iOS.ipa` ke iPhone dari Windows

Kamu tidak perlu akun Apple Developer berbayar (\$99/tahun). Cukup pakai Apple ID biasa dan aplikasi gratis **Sideloadly** di Windows:

1. Unduh & pasang **Sideloadly** dari **https://sideloadly.io/** (pastikan iTunes & iCloud versi web Apple juga terpasang sesuai petunjuk di halaman Sideloadly).
2. Hubungkan iPhone ke PC Windows dengan kabel data, lalu ketuk **Percayai (Trust)** di layar iPhone.
3. Buka **Sideloadly**:
   - Tarik file **`OfflineMusic-iOS.ipa`** ke kotak **IPA** di Sideloadly.
   - Masukkan alamat email **Apple ID** kamu.
   - Klik **Start** (masukkan password / kode 2FA Apple ID jika diminta pertama kali).
4. Setelah 100% selesai, khusus pemakaian pertama kali di iPhone:
   - Buka **Pengaturan → Umum → VPN & Manajemen Perangkat** → pilih Apple ID kamu → ketuk **Percayai (Trust)**.
   - Untuk **iOS 16 ke atas**, aktifkan juga **Pengaturan → Privasi & Keamanan → Mode Pengembang (Developer Mode)** sekali saja.
5. **Selesai!** Aplikasi **Offline Music** sudah terpasang mandiri di Home Screen iPhone tanpa perlu dicolok ke komputer lagi.

> **Tips alternatif:** File `OfflineMusic-iOS.ipa` yang sama juga kompatibel langsung dengan **SideStore**, **AltStore**, **LiveContainer**, maupun **TrollStore** (cukup kirim `.ipa` ke iPhone lalu buka lewat aplikasi tersebut).

---

## Langkah 3 — Pindah Ratusan Lagu Sekaligus ke iPhone

Aplikasi sudah dikonfigurasi agar muncul otomatis di aplikasi **File** iOS dan **File Sharing** Windows:

- **Langsung di iPhone (AirDrop / aplikasi File):**
  Buka aplikasi **File (Files) → Di iPhone Saya (On My iPhone) → Offline Music**, lalu taruh file lagu (`MP3`, `FLAC`, `M4A`, `WAV`, `AAC`, `OGG`, `OPUS`) maupun lirik (`.lrc`). Begitu kamu membuka **Offline Music**, semua lagu & lirik otomatis terdeteksi!
- **Dari PC Windows (iTunes / aplikasi Apple Devices):**
  Colok iPhone → buka menu **Berbagi File (File Sharing) → Offline Music** → seret seluruh file lagu & `.lrc` dari folder musik PC kamu ke sana. Saat aplikasi dibuka di iPhone, seluruh koleksi langsung masuk otomatis.
