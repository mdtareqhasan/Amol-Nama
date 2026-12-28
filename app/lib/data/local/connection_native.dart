import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.dart';

/// Opens the local SQLite cache as a file in the documents directory.
AppDatabase openAppDatabase({String name = 'amolnama'}) {
  return AppDatabase(driftDatabase(name: name));
}

/// In-memory database for tests and for the offline demo mode.
AppDatabase openMemoryDatabase() => AppDatabase(NativeDatabase.memory());
