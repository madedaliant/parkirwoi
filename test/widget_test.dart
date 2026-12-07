import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkirwoi/app.dart';
import 'package:parkirwoi/data/parking_controller.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final now = DateTime(2026, 12, 6, 10, 0);
  late ParkingController controller;

  setUpAll(() => sqfliteFfiInit());

  setUp(() async {
    controller = await _openWidgetController(now: now);
  });

  tearDown(() => controller.close());

  testWidgets('dashboard tampil dan bisa pindah ke tab Terparkir & Laporan',
      (tester) async {
    await tester.pumpWidget(ParkirWoiApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('OKUPANSI PARKIR'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
        find.text('Belum ada aktivitas. Catat kendaraan masuk untuk memulai.'),
        findsOneWidget);

    await tester.tap(find.text('Terparkir'));
    await tester.pumpAndSettle();
    expect(find.text('Kendaraan terparkir'), findsOneWidget);
    expect(find.text('Tidak ada kendaraan di kategori ini.'), findsOneWidget);

    await tester.tap(find.text('Laporan'));
    await tester.pumpAndSettle();
    expect(find.text('Laporan pendapatan'), findsOneWidget);
    expect(find.text('Rp0'), findsWidgets);
  });

  testWidgets('mencatat kendaraan masuk dari dashboard', (tester) async {
    await tester.pumpWidget(ParkirWoiApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kendaraan masuk'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'D 4321 XY');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('D 4321 XY'), findsOneWidget);
  });

  testWidgets('mode data uji menampilkan empat kendaraan', (tester) async {
    await controller.close();
    controller = await _openWidgetController(now: now, testData: true);

    await tester.pumpWidget(ParkirWoiApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Terparkir'));
    await tester.pumpAndSettle();

    expect(find.text('Semua · 4'), findsOneWidget);
    expect(find.text('Mobil · 2'), findsOneWidget);
    expect(find.text('Motor · 2'), findsOneWidget);
  });
}

Future<ParkingController> _openWidgetController({
  DateTime? now,
  bool testData = false,
}) =>
    ParkingController.open(
      now: now,
      testData: testData,
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: ':memory:',
      singleInstance: false,
    );
