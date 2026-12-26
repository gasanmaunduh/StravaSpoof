# StravaSpoof

Tweak RootHide untuk iPhone 6s (iOS 15.8) yang membuat Strava versi lama tidak lagi memaksa update.

Strava versi terbaru membutuhkan iOS 18, jadi iPhone 6s tidak bisa update. Tweak ini melaporkan versi aplikasi sebagai 494.0.1 khusus di dalam Strava, sehingga layar "Update Strava" tidak muncul.

## Cara kerja

- Filter hanya `com.strava.stravaride` — tidak masuk ke aplikasi lain.
- Spoof `CFBundleShortVersionString` menjadi `494.0.1` lewat swizzle `NSBundle`.
- Menekan alert update Strava bila muncul.
- Tanpa akses jaringan, tanpa menyentuh kredensial.

## Pasang

1. Unduh `id.dylan.stravaspoof_1.0.0_iphoneos-arm64e.deb`.
2. Pasang lewat Sileo/Filza di Dopamine RootHide.
3. Respring.
4. Pastikan Strava **tidak** masuk blacklist RootHide Manager.

Teruji 26 Desember 2026 di iPhone 6s iOS 15.8: layar paksa update hilang, Strava terbuka normal.

## Copot

Uninstall StravaSpoof dari Sileo, lalu respring.

## Catatan

Kalau Strava menaikkan versi minimumnya lagi, naikkan nomor spoof di `spoof.m` (`kSpoofVersion`) dan bangun ulang.
