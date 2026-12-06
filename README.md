<<<<<<< HEAD
# VAYRO Driver

## File utama
- `lib/main.dart`: Splash VAYRO, dashboard Google Maps, GPS, status online/offline, pendapatan, riwayat, profil.
- `pubspec.yaml`: dependency Flutter.
- `android_AndroidManifest.xml`: izin Android dan metadata Google Maps.
- `.github/workflows/build.yml`: build APK melalui GitHub Actions.

## Cara pakai
1. Salin semua file ke repository Flutter Anda.
2. Jika folder `android/` belum ada, jalankan:
   `flutter create --project-name vayro_driver --platforms=android --org com.vayro.driver .`
3. Masukkan logo resmi Anda sebagai `assets/images/vayro_logo.png`. Tanpa logo, aplikasi menampilkan huruf V.
4. Aktifkan Maps SDK for Android dan billing di Google Cloud, lalu buat API key.
5. GitHub → Settings → Secrets and variables → Actions → New repository secret:
   Name `GOOGLE_MAPS_API_KEY`, value API key Google Maps.
6. Jalankan Actions → Build VAYRO Driver APK.

Batasi API key di Google Cloud ke Android app package `com.vayro.driver` dan SHA-1 sertifikat yang sesuai. Jangan letakkan key di source code.

Penting: Google Maps dan pembacaan GPS diimplementasikan. Tombol online/offline, pesanan, pendapatan, riwayat dan profil masih demo UI, belum terhubung ke backend/API server.
=======
# vayro-driver
>>>>>>> 86ee90c20a24df7ec13190d0d31df23d9036a16c
