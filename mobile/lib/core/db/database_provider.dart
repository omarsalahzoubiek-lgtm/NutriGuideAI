import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';
import 'database_key_store.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final keys = ref.watch(databaseKeyStoreProvider);
  final database = AppDatabase(LazyDatabase(() => openConnection(keys)));
  ref.onDispose(() {
    unawaited(database.close());
  });
  return database;
});
