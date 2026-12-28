/// Platform-conditional database connection.
library;
///
/// Native platforms use a SQLite file in the documents directory; the web uses
/// the drift WASM worker shipped in `web/`. The native implementation must
/// never be imported on the web, because it pulls in `dart:ffi`.
export 'connection_native.dart' if (dart.library.js_interop) 'connection_web.dart';
