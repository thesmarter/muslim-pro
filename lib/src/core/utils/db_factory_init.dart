/// Sets the global sqflite [DatabaseFactory] for the current platform:
/// FFI on desktop, the sqflite plugin default on Android/iOS, and the
/// WASM/IndexedDB factory on web. Conditional so neither `dart:ffi`
/// nor web-only libraries leak into the wrong build.
library;

export 'db_factory_init_stub.dart'
    if (dart.library.io) 'db_factory_init_io.dart'
    if (dart.library.js_interop) 'db_factory_init_web.dart';
