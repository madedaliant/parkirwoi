import 'package:sqflite_common/sqlite_api.dart';

DatabaseFactory getSqliteDatabaseFactory() =>
    throw UnsupportedError('SQLite tidak didukung pada platform ini.');

Future<String> getSqliteDatabasePath(String name) =>
    throw UnsupportedError('SQLite tidak didukung pada platform ini.');
