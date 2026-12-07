import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DatabaseFactory getSqliteDatabaseFactory() {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    return databaseFactoryFfi;
  }
  return sqflite.databaseFactory;
}

Future<String> getSqliteDatabasePath(String name) async {
  if (Platform.isWindows || Platform.isLinux) {
    final supportDirectory = await getApplicationSupportDirectory();
    final databaseDirectory =
        Directory(path.join(supportDirectory.path, 'ParkirWoi'));
    await databaseDirectory.create(recursive: true);
    return path.join(databaseDirectory.path, name);
  }
  return name;
}
