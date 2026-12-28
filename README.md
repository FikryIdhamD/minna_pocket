# Minna Pocket

Aplikasi pendamping belajar bahasa Jepang berbasis *Minna no Nihongo Shokyu I* (Bab 1–25), dirancang *offline-first* dengan dukungan tutor AI opsional (Gemini).

## Fitur Utama

- **Materi per Bab (Bab 1–25):** Kosakata, Bunkei, Reibun, Kaiwa, Renshuu A/B/C, Mondai, Bunpou, dan Sankou.
- **Tampilan Teks Jepang Interaktif:** Mode `あ | Ro` (Kana/Kanji atau Romaji), ketuk kanji untuk melihat furigana, ukuran huruf yang dapat diatur, serta tekan lama untuk TTS, bookmark, dan salin.
- **Audio & Pengucapan:** Pemutar audio materi buku (kecepatan `0.75×` / `1×`, ulang baris) dan Text-to-Speech (TTS).
- **Latihan & Evaluasi:** Mondaishuu, Fukushuu/Matome, dan Latihan Campuran.
- **Hafalan (SRS):** Kartu hafalan & kuis untuk Hiragana, Katakana, dan Kanji per bab dengan penjadwalan SM-2 (`Lupa`, `Susah`, `Bisa`, `Mudah`).
- **Tutor AI (Opsional):** Integrasi Gemini API (BYOK) di Pengaturan AI untuk penjelasan kalimat, penyederhanaan tata bahasa, dan contoh jawaban sesuai konteks bab.

## Menjalankan & Build

```powershell
flutter pub get
flutter test
flutter run --flavor book1 -t lib/main/main_book1.dart
```

### Build APK (Book 1)

```powershell
flutter build apk --release --flavor book1 -t lib/main/main_book1.dart
```

Hasil build berada di `build/app/outputs/flutter-apk/app-book1-release.apk`.  
Untuk rilis produksi dengan tanda tangan *keystore* sendiri (bukan debug key), siapkan `android/key.properties` sesuai panduan di [docs/08_Build_Rilis.md](docs/08_Build_Rilis.md).

## Pengembangan Cloud / Remote

- **Antigravity Remote Agents / GitHub Codespaces:** konekkan repo GitHub ini ke Antigravity Remote Agents (tanpa laptop nyala), atau buka lewat Codespaces / VS Code Dev Containers ([`.devcontainer/`](.devcontainer/)) untuk menjalankan `flutter analyze`, `flutter test`, dan build APK.
- **GitHub Actions CI:** setiap push/PR ke `main` menjalankan validasi data (`tools/validate.py book1`), `flutter analyze`, `flutter test`, membangun APK debug `android-arm64`, serta mengunggah artifact `minna-pocket-book1-debug` ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)). Build APK rilis bertanda tangan tetap dipicu lewat tag `v*` di [`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml).
- **Firebase App Distribution:** project `minna-pocket-app` (`id.minnapocket.book1`, App ID `1:925802260896:android:f23410497c43236c24dcc5`). Aktifkan App Distribution + buat group `testers` di Firebase Console, lalu isi GitHub Secret `FIREBASE_SERVICE_ACCOUNT` agar tiap push ke `main` otomatis mengirim APK ke HP.
