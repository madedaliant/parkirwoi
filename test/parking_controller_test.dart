import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:parkirwoi/data/parking_controller.dart';
import 'package:parkirwoi/models/parking_entry.dart';
import 'package:parkirwoi/models/vehicle_type.dart';
import 'package:parkirwoi/utils/formatters.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  final now = DateTime(2026, 12, 6, 10, 0);
  late ParkingController controller;

  setUpAll(() => sqfliteFfiInit());

  setUp(() async {
    controller = await _openTestController(now: now);
  });

  tearDown(() => controller.close());

  test('memulai dengan data kosong', () {
    expect(controller.occupied(VehicleType.mobil), 0);
    expect(controller.occupied(VehicleType.motor), 0);
    expect(controller.totalParked, 0);
    expect(controller.recentActivities(), isEmpty);

    final report = controller.reportFor(now);
    expect(report.totalVehicles, 0);
    expect(report.totalRevenue, 0);
  });

  test('fixture uji memuat kendaraan dengan durasi yang ditentukan', () async {
    final testController = await _openTestController(now: now, testData: true);
    addTearDown(testController.close);

    expect(testController.totalParked, 4);
    expect(testController.occupied(VehicleType.motor), 2);
    expect(testController.occupied(VehicleType.mobil), 2);
    expect(testController.findByPlate('DK 1111 AA')!.feeAt(now), 0);
    expect(testController.findByPlate('DK 2222 BB')!.feeAt(now), 4000);
    expect(testController.findByPlate('DK 3333 CC')!.feeAt(now), 5000);
    expect(testController.findByPlate('DK 4444 DD')!.feeAt(now), 30000);
  });

  test('kendaraan dan laporan tetap ada setelah controller dibuka ulang',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('parkirwoi-sqlite-test-');
    final databasePath = path.join(directory.path, 'parkirwoi.db');
    var persistedController = await _openTestController(
      now: now,
      databasePath: databasePath,
      singleInstance: true,
    );

    try {
      expect(
        await persistedController.checkIn(
          'D 1234 AA',
          VehicleType.mobil,
          at: now,
        ),
        isNull,
      );
      await persistedController.close();

      persistedController = await _openTestController(
        now: now,
        databasePath: databasePath,
        singleInstance: true,
      );
      expect(persistedController.totalParked, 1);
      expect(
        await persistedController.checkIn(
          'D1234AA',
          VehicleType.mobil,
          at: now,
        ),
        contains('sudah'),
      );

      final entry = persistedController.parked.single;
      expect(
        await persistedController.checkOut(
          entry,
          at: now.add(const Duration(minutes: 11)),
        ),
        5000,
      );
      await persistedController.close();

      persistedController = await _openTestController(
        now: now,
        databasePath: databasePath,
        singleInstance: true,
      );
      expect(persistedController.totalParked, 0);
      expect(persistedController.reportFor(now).totalRevenue, 5000);
      expect(persistedController.recentActivities().first.fee, 5000);
    } finally {
      await persistedController.close();
      await directory.delete(recursive: true);
    }
  });

  test('tarif memberi gratis 10 menit dan menghitung jam bertingkat', () {
    final entry = ParkingEntry(
      plate: 'B 1 A',
      type: VehicleType.mobil,
      entryTime: now,
    );
    expect(entry.feeAt(now.add(const Duration(minutes: 10))), 0);
    expect(entry.feeAt(now.add(const Duration(minutes: 10, microseconds: 1))),
        5000);
    expect(entry.feeAt(now.add(const Duration(minutes: 60))), 5000);
    expect(entry.feeAt(now.add(const Duration(minutes: 60, microseconds: 1))),
        8000);

    final motor = ParkingEntry(
      plate: 'B 2 A',
      type: VehicleType.motor,
      entryTime: now,
    );
    expect(motor.feeAt(now.add(const Duration(minutes: 60))), 2000);
    expect(motor.feeAt(now.add(const Duration(minutes: 60, microseconds: 1))),
        3000);
  });

  test('biaya maksimal satu sesi tidak terlampaui', () {
    final mobil = ParkingEntry(
      plate: 'B 1 A',
      type: VehicleType.mobil,
      entryTime: now,
    );
    final motor = ParkingEntry(
      plate: 'B 2 A',
      type: VehicleType.motor,
      entryTime: now,
    );
    expect(mobil.feeAt(now.add(const Duration(days: 2))), 30000);
    expect(motor.feeAt(now.add(const Duration(days: 2))), 10000);
  });

  test('normalisasi plat', () {
    expect(ParkingController.normalizePlate('b1234kpa'), 'B 1234 KPA');
    expect(ParkingController.normalizePlate('B  5821  FQ'), 'B 5821 FQ');
    expect(ParkingController.normalizePlate('1234'), isNull);
  });

  test('checkIn menolak plat ganda dan format salah', () async {
    expect(
      await controller.checkIn('B 1234 KPA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(
      await controller.checkIn('b1234kpa', VehicleType.mobil, at: now),
      contains('sudah'),
    );
    expect(
      await controller.checkIn('???', VehicleType.mobil, at: now),
      isNotNull,
    );
    expect(
      await controller.checkIn('', VehicleType.mobil, at: now),
      isNotNull,
    );
  });

  test('checkIn menolak saat slot penuh', () async {
    expect(
      await controller.checkIn('D 1 AA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(
      await controller.checkIn('D 2 AA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(
      await controller.checkIn('D 3 AA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(
      await controller.checkIn('D 4 AA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(
      await controller.checkIn('D 5 AA', VehicleType.mobil, at: now),
      isNull,
    );
    expect(controller.isFull(VehicleType.mobil), isTrue);
    expect(
      await controller.checkIn('D 6 AA', VehicleType.mobil, at: now),
      contains('penuh'),
    );
  });

  test('checkOut menambah pendapatan hari ini', () async {
    await controller.checkIn('B 1234 KPA', VehicleType.mobil, at: now);
    final entry = controller.parked.first;
    final fee = await controller.checkOut(
      entry,
      at: now.add(const Duration(minutes: 11)),
    );

    expect(fee, 5000);
    expect(controller.occupied(VehicleType.mobil), 0);

    final report = controller.reportFor(now);
    expect(report.mobil.count, 1);
    expect(report.totalRevenue, 5000);
    expect(controller.recentActivities().first.plate, 'B 1234 KPA');
  });

  test('format rupiah, jam, dan tanggal', () {
    expect(formatRupiah(324000), 'Rp324.000');
    expect(formatRupiah(2000), 'Rp2.000');
    expect(formatTime(DateTime(2026, 12, 6, 9, 5)), '09.05');
    expect(formatDateLong(DateTime(2026, 12, 6)), 'Minggu, 6 Des 2026');
  });
}

Future<ParkingController> _openTestController({
  DateTime? now,
  bool testData = false,
  String databasePath = ':memory:',
  bool singleInstance = false,
}) =>
    ParkingController.open(
      now: now,
      testData: testData,
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
      singleInstance: singleInstance,
    );
