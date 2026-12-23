import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Native: desktop uses the FFI factory (as before); Android/iOS keep
/// the sqflite plugin's default factory, which the plugin registers.
Future<void> initDatabaseFactory() async {
  if (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS) {
    return;
  }
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}
