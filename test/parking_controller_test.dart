import 'package:flutter_test/flutter_test.dart';
import 'package:parkirwoi/data/parking_controller.dart';
import 'package:parkirwoi/models/parking_entry.dart';
import 'package:parkirwoi/models/vehicle_type.dart';
import 'package:parkirwoi/utils/formatters.dart';

void main() {
  final now = DateTime(2026, 12, 6, 10, 0);
  late ParkingController controller;

  setUp(() => controller = ParkingController(now: now));

  test('memulai dengan data kosong', () {
    expect(controller.occupied(VehicleType.mobil), 0);
    expect(controller.occupied(VehicleType.motor), 0);
    expect(controller.totalParked, 0);
    expect(controller.recentActivities(), isEmpty);

    final report = controller.reportFor(now);
    expect(report.totalVehicles, 0);
    expect(report.totalRevenue, 0);
  });

  test('tarif dibulatkan ke atas per jam, minimum 1 jam', () {
    final entry = ParkingEntry(
      plate: 'B 1 A',
      type: VehicleType.mobil,
      entryTime: DateTime(2026, 12, 6, 9, 0),
    );
    expect(entry.feeAt(DateTime(2026, 12, 6, 9, 0)), 5000);
    expect(entry.feeAt(DateTime(2026, 12, 6, 10, 0)), 5000);
    expect(entry.feeAt(DateTime(2026, 12, 6, 10, 1)), 10000);
  });

  test('normalisasi plat', () {
    expect(ParkingController.normalizePlate('b1234kpa'), 'B 1234 KPA');
    expect(ParkingController.normalizePlate('B  5821  FQ'), 'B 5821 FQ');
    expect(ParkingController.normalizePlate('1234'), isNull);
  });

  test('checkIn menolak plat ganda dan format salah', () {
    expect(
        controller.checkIn('B 1234 KPA', VehicleType.mobil, at: now), isNull);
    expect(
      controller.checkIn('b1234kpa', VehicleType.mobil, at: now),
      contains('sudah'),
    );
    expect(controller.checkIn('???', VehicleType.mobil, at: now), isNotNull);
    expect(controller.checkIn('', VehicleType.mobil, at: now), isNotNull);
  });

  test('checkIn menolak saat slot penuh', () {
    expect(controller.checkIn('D 1 AA', VehicleType.mobil, at: now), isNull);
    expect(controller.checkIn('D 2 AA', VehicleType.mobil, at: now), isNull);
    expect(controller.checkIn('D 3 AA', VehicleType.mobil, at: now), isNull);
    expect(controller.checkIn('D 4 AA', VehicleType.mobil, at: now), isNull);
    expect(controller.checkIn('D 5 AA', VehicleType.mobil, at: now), isNull);
    expect(controller.isFull(VehicleType.mobil), isTrue);
    expect(controller.checkIn('D 6 AA', VehicleType.mobil, at: now),
        contains('penuh'));
  });

  test('checkOut menambah pendapatan hari ini', () {
    controller.checkIn('B 1234 KPA', VehicleType.mobil, at: now);
    final entry = controller.parked.first;
    final fee = controller.checkOut(entry, at: now);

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
