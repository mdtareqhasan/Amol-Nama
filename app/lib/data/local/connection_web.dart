import 'package:drift_flutter/drift_flutter.dart';

import 'app_database.dart';

/// Opens the local SQLite cache in the browser through the drift WASM worker
/// shipped in `web/` (`sqlite3.wasm` + `drift_worker.js`).
AppDatabase openAppDatabase({String name = 'amolnama'}) {
  return AppDatabase(
    driftDatabase(
      name: name,
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );
}

/// An in-memory database is only used by the VM test suite.
AppDatabase openMemoryDatabase() =>
    throw UnsupportedError('openMemoryDatabase is only available on the VM');
