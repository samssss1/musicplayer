# Offline Music (`musicplayer`)

Pemutar musik offline pribadi bergaya Spotify dengan antarmuka Bahasa Indonesia. Semua pemutaran berjalan **100% offline** dari penyimpanan aplikasi, tanpa iklan dan tanpa kuota.

## Fitur Utama

- **Pemutaran 100% Offline & Latar Belakang**: Mendukung `MP3`, `FLAC`, `M4A`, `AAC`, `WAV`, `OGG`, `OPUS`, dan `AIFF`, lengkap dengan kontrol notifikasi & layar kunci (`just_audio_background`).
- **Pembaca Metadata Otomatis**: Membaca judul, artis, album, durasi, sampul album, serta lirik tertanam secara otomatis di *background isolate*.
- **Lirik Sinkron (`.lrc`)**: Mendukung file `.lrc` (termasuk multi-timestamp & `[offset:]`) dengan sorotan lirik otomatis mengikuti ketukan lagu dan ketuk-baris untuk melompat ke waktu tersebut.
- **Koleksi & Playlist**: Lagu Disukai, Baru Diputar, Paling Sering Diputar, pengelompokan Artis & Album, pencarian instan, serta manajemen Playlist (buat, ganti nama, urutkan ulang lagu).
- **Equalizer & Sleep Timer**:
  - 8 preset equalizer (*Datar, Bass Boost, Vokal, Treble, Pop, Rock, Akustik, Elektronik*) + pengaturan pita dB perangkat Android.
  - Sleep Timer dengan *fade-out* halus atau berhenti otomatis di akhir lagu.
- **Jelajah Musik Gratis Legal**: Katalog & pengunduh langsung lagu Creative Commons dari **Jamendo** (opsional dengan Client ID gratis dari `devportal.jamendo.com`) serta pintasan ke sumber bebas royalti (FMA, YouTube Audio Library, Pixabay Music, Musopen, Internet Archive).

## Menjalankan Proyek

```bash
flutter pub get
flutter run
```
