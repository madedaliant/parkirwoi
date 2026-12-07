import 'package:flutter/foundation.dart';

import '../models/daily_report.dart';
import '../models/parking_activity.dart';
import '../models/parking_entry.dart';
import '../models/vehicle_type.dart';

/// State aplikasi (in-memory). Ganti dengan repository + database/API
/// saat prototype ini dikembangkan.
class ParkingController extends ChangeNotifier {
  ParkingController({DateTime? now})
      : this._(now ?? DateTime.now(), seedTestData: false);

  ParkingController.withTestData({DateTime? now})
      : this._(now ?? DateTime.now(), seedTestData: true);

  ParkingController._(DateTime current, {required bool seedTestData}) {
    _today = DateTime(current.year, current.month, current.day);
    if (!seedTestData) return;

    final entries = [
      ParkingEntry(
        plate: 'DK 1111 AA',
        type: VehicleType.motor,
        entryTime: current.subtract(const Duration(minutes: 8)),
      ),
      ParkingEntry(
        plate: 'DK 2222 BB',
        type: VehicleType.motor,
        entryTime: current.subtract(const Duration(hours: 2, minutes: 15)),
      ),
      ParkingEntry(
        plate: 'DK 3333 CC',
        type: VehicleType.mobil,
        entryTime: current.subtract(const Duration(hours: 1)),
      ),
      ParkingEntry(
        plate: 'DK 4444 DD',
        type: VehicleType.mobil,
        entryTime: current.subtract(const Duration(hours: 15)),
      ),
    ]..sort((a, b) => b.entryTime.compareTo(a.entryTime));

    _parked.addAll(entries);
    _activities.addAll(
      entries.map(
        (entry) => ParkingActivity(
          plate: entry.plate,
          type: entry.type,
          kind: ActivityKind.masuk,
          time: entry.entryTime,
        ),
      ),
    );
  }

  /// Plat Indonesia: 1-2 huruf, 1-4 angka, 0-3 huruf. Contoh: DK 2763 CK
  static final _platePattern =
      RegExp(r'^([A-Z]{1,2})\s*(\d{1,4})\s*([A-Z]{0,3})$');

  final List<ParkingEntry> _parked = [];
  final List<ParkingActivity> _activities = [];
  final Map<DateTime, Map<VehicleType, TypeSummary>> _exitsByDay = {};
  late final DateTime _today;

  // ---------- Query ----------

  DateTime get today => _today;

  List<ParkingEntry> get parked => List.unmodifiable(_parked);
  int get totalParked => _parked.length;

  List<ParkingEntry> parkedOf(VehicleType? type) =>
      type == null ? parked : _parked.where((e) => e.type == type).toList();

  int occupied(VehicleType type) => _parked.where((e) => e.type == type).length;
  int available(VehicleType type) => type.capacity - occupied(type);
  bool isFull(VehicleType type) => available(type) <= 0;

  List<ParkingActivity> recentActivities({int limit = 3}) =>
      _activities.take(limit).toList();

  ParkingEntry? findByPlate(String plate) {
    for (final e in _parked) {
      if (e.plate == plate) return e;
    }
    return null;
  }

  // ---------- Command ----------

  /// "dk2763ck" -> "DK 2763 CK". Mengembalikan null jika format tidak valid.
  static String? normalizePlate(String raw) {
    final m = _platePattern.firstMatch(raw.trim().toUpperCase());
    if (m == null) return null;
    final suffix = m.group(3)!;
    final base = '${m.group(1)} ${m.group(2)}';
    return suffix.isEmpty ? base : '$base $suffix';
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  String? checkIn(String rawPlate, VehicleType type, {DateTime? at}) {
    if (rawPlate.trim().isEmpty) return 'Nomor plat wajib diisi.';
    final plate = normalizePlate(rawPlate);
    if (plate == null) return 'Format plat tidak valid. Contoh: DK 2763 CK';
    if (isFull(type)) return 'Slot ${type.label.toLowerCase()} sudah penuh.';
    if (findByPlate(plate) != null) return '$plate sudah tercatat parkir.';

    final time = at ?? DateTime.now();
    _parked.insert(0, ParkingEntry(plate: plate, type: type, entryTime: time));
    _activities.insert(
      0,
      ParkingActivity(
          plate: plate, type: type, kind: ActivityKind.masuk, time: time),
    );
    notifyListeners();
    return null;
  }

  /// Mengembalikan biaya parkir (0 jika kendaraan tidak ditemukan).
  int checkOut(ParkingEntry entry, {DateTime? at}) {
    final time = at ?? DateTime.now();
    if (!_parked.remove(entry)) return 0;

    final fee = entry.feeAt(time);
    _activities.insert(
      0,
      ParkingActivity(
          plate: entry.plate,
          type: entry.type,
          kind: ActivityKind.keluar,
          time: time),
    );
    final day = DateTime(time.year, time.month, time.day);
    final exits = _exitsByDay.putIfAbsent(
      day,
      () => {
        for (final type in VehicleType.values)
          type: const TypeSummary(count: 0, revenue: 0),
      },
    );
    exits[entry.type] =
        exits[entry.type]! + TypeSummary(count: 1, revenue: fee);
    notifyListeners();
    return fee;
  }

  // ---------- Laporan ----------

  DailyReport reportFor(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final exits = _exitsByDay[day];
    return DailyReport(
      date: day,
      mobil:
          exits?[VehicleType.mobil] ?? const TypeSummary(count: 0, revenue: 0),
      motor:
          exits?[VehicleType.motor] ?? const TypeSummary(count: 0, revenue: 0),
    );
  }
}
