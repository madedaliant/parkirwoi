# ParkirWoi (prototype Flutter)

Prototype aplikasi pencatatan parkir Mobil & Motor, dibuat dari 3 halaman mockup:
**Dashboard**, **Kendaraan terparkir**, dan **Laporan pendapatan**.

## Menjalankan

Folder ini berisi kode Dart (`lib/`, `test/`, `pubspec.yaml`). Untuk menjalankan
prototype di Chrome, buat dukungan web sekali:

```bash
cd parkirwoi
flutter create . --project-name parkirwoi --platforms=web
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
flutter test
```

SQLite untuk Chrome memakai WebAssembly dan IndexedDB. File WASM/worker yang
dihasilkan oleh perintah setup perlu disertakan saat build web.

Untuk mencoba UI dengan empat kendaraan uji, jalankan:

```bash
flutter run -d chrome --dart-define=PARKIRWOI_TEST_DATA=true
```

Tanpa flag tersebut, data uji tidak dimuat dan database aplikasi yang sudah ada tetap digunakan.
`flutter create .` hanya menambahkan folder platform, kode di `lib/` tidak ditimpa.
Setelah itu, untuk menjalankan lagi cukup gunakan `flutter run -d chrome`.
Data mode uji disimpan pada database terpisah dari data aplikasi.

## Struktur

```
lib/
  main.dart, app.dart          entry point + MaterialApp
  theme/app_theme.dart         warna & tema (dari mockup)
  models/                      VehicleType, ParkingEntry, ParkingActivity, DailyReport
  data/parking_controller.dart state aplikasi + aturan bisnis
  data/sqlite_database_factory.dart pemilihan SQLite per platform
  data/parking_scope.dart      InheritedNotifier pengganti provider
  screens/                     dashboard, parked, report, home_shell (bottom nav)
  sheets/                      bottom sheet: kendaraan masuk, pilih keluar, konfirmasi biaya
  widgets/                     AppCard, OccupancyCard, ParkedVehicleTile, bottom nav, dll.
  utils/formatters.dart        Rp5.000, 09.32, "Minggu, 6 Des 2026"
test/                          unit test controller + widget test
```

## Fitur yang sudah jalan

- Okupansi Mobil (5 slot) dan Motor (7 slot) dihitung dari daftar kendaraan terparkir.
- **Kendaraan masuk**: input plat (otomatis dirapikan jadi `B 1234 KPA`), pilih jenis,
  validasi format, plat ganda, dan slot penuh.
- **Kendaraan keluar**: pilih dari daftar (atau ketuk baris di tab Terparkir), lihat
  durasi + total bayar, konfirmasi.
- Tarif: 10 menit pertama gratis; tarif jam pertama Mobil Rp5.000 dan Motor Rp2.000,
  jam berikutnya masing-masing Rp3.000 dan Rp1.000, dengan batas Rp30.000/Rp10.000 per sesi.
- Filter Semua / Mobil / Motor di tab Terparkir.
- Laporan harian dengan navigasi tanggal, berdasarkan kendaraan yang keluar lewat aplikasi.

## Catatan

- Data parkir dan riwayat disimpan di SQLite dan tetap tersedia setelah aplikasi dibuka ulang.
- Pada Chrome, SQLite disimpan di IndexedDB pada origin browser yang digunakan.
- Mode data uji memakai database terpisah agar tidak bercampur dengan data aplikasi.
- Font desain asli adalah Inter. Tanpa font itu, Flutter memakai font bawaan
  platform. Cara menambahkan Inter ada di komentar `pubspec.yaml`.
