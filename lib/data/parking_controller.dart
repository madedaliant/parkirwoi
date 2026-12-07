import 'package:flutter/foundation.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../models/daily_report.dart';
import '../models/parking_activity.dart';
import '../models/parking_entry.dart';
import '../models/vehicle_type.dart';
import 'parking_storage_exception.dart';
import 'sqlite_database_factory.dart';

/// State aplikasi yang dimuat dan disimpan melalui database SQLite.
class ParkingController extends ChangeNotifier {
  ParkingController._(this._database, DateTime current)
      : _today = DateTime(current.year, current.month, current.day);

  static const _databaseName = 'parkirwoi.db';
  static const _databaseVersion = 1;

  static Future<ParkingController> open({
    DateTime? now,
    bool testData = false,
    DatabaseFactory? databaseFactory,
    String? databasePath,
    bool singleInstance = true,
  }) async {
    final current = now ?? DateTime.now();
    final factory = databaseFactory ?? getSqliteDatabaseFactory();
    final name = testData ? 'parkirwoi_test.db' : _databaseName;
    final path = databasePath ?? await getSqliteDatabasePath(name);

    Database? openedDatabase;
    try {
      final database = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          singleInstance: singleInstance,
          onCreate: _createSchema,
        ),
      );
      openedDatabase = database;
      final controller = ParkingController._(database, current);
      await controller._load();
      if (testData &&
          controller._parked.isEmpty &&
          controller._activities.isEmpty) {
        await controller._seedTestData(current);
      }
      return controller;
    } on DatabaseException catch (error, stackTrace) {
      if (openedDatabase != null) await openedDatabase.close();
      Error.throwWithStackTrace(
        ParkingStorageException(
          'Tidak dapat membuka database parkir.',
          cause: error,
        ),
        stackTrace,
      );
    }
  }

  static Future<void> _createSchema(Database database, int version) async {
    await database.execute('''
      CREATE TABLE parking_entries (
        plate TEXT PRIMARY KEY NOT NULL,
        type TEXT NOT NULL,
        entry_time INTEGER NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE parking_activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plate TEXT NOT NULL,
        type TEXT NOT NULL,
        kind TEXT NOT NULL,
        time INTEGER NOT NULL,
        fee INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await database.execute(
      'CREATE INDEX parking_activities_time_idx '
      'ON parking_activities(time DESC, id DESC)',
    );
    await database.execute(
      'CREATE INDEX parking_activities_kind_time_idx '
      'ON parking_activities(kind, time)',
    );
  }

  /// Plat Indonesia: 1-2 huruf, 1-4 angka, 0-3 huruf. Contoh: DK 2763 CK
  static final _platePattern =
      RegExp(r'^([A-Z]{1,2})\s*(\d{1,4})\s*([A-Z]{0,3})$');

  final List<ParkingEntry> _parked = [];
  final List<ParkingActivity> _activities = [];
  final Map<DateTime, Map<VehicleType, TypeSummary>> _exitsByDay = {};
  final Database _database;
  final DateTime _today;
  bool _closed = false;

  Future<void> _load() async {
    final parkedRows = await _database.query(
      'parking_entries',
      orderBy: 'entry_time DESC',
    );
    _parked.addAll(parkedRows.map(_entryFromRow));

    final activityRows = await _database.query(
      'parking_activities',
      orderBy: 'id DESC',
      limit: 100,
    );
    _activities.addAll(activityRows.map(_activityFromRow));

    final exitRows = await _database.query(
      'parking_activities',
      columns: ['type', 'time', 'fee'],
      where: 'kind = ?',
      whereArgs: [ActivityKind.keluar.name],
    );
    for (final row in exitRows) {
      final type = VehicleType.values.byName(row['type']! as String);
      final time = DateTime.fromMillisecondsSinceEpoch(row['time']! as int);
      final day = DateTime(time.year, time.month, time.day);
      final dailyTotals = _exitsByDay.putIfAbsent(
        day,
        () => {
          for (final vehicleType in VehicleType.values)
            vehicleType: const TypeSummary(count: 0, revenue: 0),
        },
      );
      dailyTotals[type] = dailyTotals[type]! +
          TypeSummary(count: 1, revenue: row['fee']! as int);
    }
  }

  Future<void> _seedTestData(DateTime current) async {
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

    for (final entry in entries.reversed) {
      final error = await checkIn(entry.plate, entry.type, at: entry.entryTime);
      if (error != null) {
        throw StateError('Data uji gagal dimuat: $error');
      }
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _database.close();
    } finally {
      super.dispose();
    }
  }

  static ParkingEntry _entryFromRow(Map<String, Object?> row) => ParkingEntry(
        plate: row['plate']! as String,
        type: VehicleType.values.byName(row['type']! as String),
        entryTime:
            DateTime.fromMillisecondsSinceEpoch(row['entry_time']! as int),
      );

  static ParkingActivity _activityFromRow(Map<String, Object?> row) =>
      ParkingActivity(
        plate: row['plate']! as String,
        type: VehicleType.values.byName(row['type']! as String),
        kind: ActivityKind.values.byName(row['kind']! as String),
        time: DateTime.fromMillisecondsSinceEpoch(row['time']! as int),
        fee: row['fee']! as int,
      );

  static Map<String, Object?> _activityValues(ParkingActivity activity) => {
        'plate': activity.plate,
        'type': activity.type.name,
        'kind': activity.kind.name,
        'time': activity.time.millisecondsSinceEpoch,
        'fee': activity.fee,
      };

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
  Future<String?> checkIn(String rawPlate, VehicleType type,
      {DateTime? at}) async {
    if (rawPlate.trim().isEmpty) return 'Nomor plat wajib diisi.';
    final plate = normalizePlate(rawPlate);
    if (plate == null) return 'Format plat tidak valid. Contoh: DK 2763 CK';

    final time = at ?? DateTime.now();
    final entry = ParkingEntry(plate: plate, type: type, entryTime: time);
    final activity = ParkingActivity(
      plate: plate,
      type: type,
      kind: ActivityKind.masuk,
      time: time,
    );

    try {
      final error = await _database.transaction<String?>((transaction) async {
        final duplicate = await transaction.query(
          'parking_entries',
          columns: ['plate'],
          where: 'plate = ?',
          whereArgs: [plate],
          limit: 1,
        );
        if (duplicate.isNotEmpty) return '$plate sudah tercatat parkir.';

        final countRows = await transaction.rawQuery(
          'SELECT COUNT(*) AS count FROM parking_entries WHERE type = ?',
          [type.name],
        );
        final occupied = countRows.single['count']! as int;
        if (occupied >= type.capacity) {
          return 'Slot ${type.label.toLowerCase()} sudah penuh.';
        }

        await transaction.insert('parking_entries', {
          'plate': entry.plate,
          'type': entry.type.name,
          'entry_time': entry.entryTime.millisecondsSinceEpoch,
        });
        await transaction.insert(
          'parking_activities',
          _activityValues(activity),
        );
        return null;
      });
      if (error != null) return error;
    } on DatabaseException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ParkingStorageException(
          'Gagal menyimpan kendaraan masuk.',
          cause: error,
        ),
        stackTrace,
      );
    }

    _parked.insert(0, entry);
    _activities.insert(0, activity);
    notifyListeners();
    return null;
  }

  /// Mengembalikan biaya parkir (0 jika kendaraan tidak ditemukan).
  Future<int> checkOut(ParkingEntry entry, {DateTime? at}) async {
    final time = at ?? DateTime.now();
    final fee = entry.feeAt(time);
    final activity = ParkingActivity(
      plate: entry.plate,
      type: entry.type,
      kind: ActivityKind.keluar,
      time: time,
      fee: fee,
    );

    try {
      final removed = await _database.transaction<bool>((transaction) async {
        final matchingEntry = await transaction.query(
          'parking_entries',
          columns: ['plate'],
          where: 'plate = ? AND type = ? AND entry_time = ?',
          whereArgs: [
            entry.plate,
            entry.type.name,
            entry.entryTime.millisecondsSinceEpoch,
          ],
          limit: 1,
        );
        if (matchingEntry.isEmpty) return false;

        await transaction.delete(
          'parking_entries',
          where: 'plate = ? AND type = ? AND entry_time = ?',
          whereArgs: [
            entry.plate,
            entry.type.name,
            entry.entryTime.millisecondsSinceEpoch,
          ],
        );
        await transaction.insert(
          'parking_activities',
          _activityValues(activity),
        );
        return true;
      });
      if (!removed) return 0;
    } on DatabaseException catch (error, stackTrace) {
      Error.throwWithStackTrace(
        ParkingStorageException(
          'Gagal menyimpan kendaraan keluar.',
          cause: error,
        ),
        stackTrace,
      );
    }

    _parked.removeWhere(
      (parkedEntry) =>
          parkedEntry.plate == entry.plate &&
          parkedEntry.type == entry.type &&
          parkedEntry.entryTime == entry.entryTime,
    );
    _activities.insert(0, activity);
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
