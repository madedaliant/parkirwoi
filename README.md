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
flutter run -d chrome
flutter test
```

`flutter create .` hanya menambahkan folder platform, kode di `lib/` tidak ditimpa.
Setelah itu, untuk menjalankan lagi cukup gunakan `flutter run -d chrome`.

## Struktur

```
lib/
  main.dart, app.dart          entry point + MaterialApp
  theme/app_theme.dart         warna & tema (dari mockup)
  models/                      VehicleType, ParkingEntry, ParkingActivity, DailyReport
  data/parking_controller.dart state in-memory (ChangeNotifier) + aturan bisnis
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
- Tarif: Mobil Rp5.000/jam, Motor Rp2.000/jam, dibulatkan ke atas per jam, minimum 1 jam.
- Filter Semua / Mobil / Motor di tab Terparkir.
- Laporan harian dengan navigasi tanggal. Data hari ini = data awal mockup
  (Rp324.000, 54 kendaraan) + kendaraan yang keluar lewat aplikasi.
  Hari lain berisi data tiruan.

## Catatan

- Data hanya disimpan di memori; tutup aplikasi = data kembali ke data awal.
- Font desain asli adalah Inter. Tanpa font itu, Flutter memakai font bawaan
  platform. Cara menambahkan Inter ada di komentar `pubspec.yaml`.
