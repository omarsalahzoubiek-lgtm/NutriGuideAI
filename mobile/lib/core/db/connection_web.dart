import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

import 'database_key_store.dart';

Future<QueryExecutor> openConnection(DatabaseKeyStore keys) async {
  final result = await WasmDatabase.open(
    databaseName: 'nutriguide',
    sqlite3Uri: Uri.base.resolve('/sqlite3.wasm'),
    driftWorkerUri: Uri.base.resolve('/drift_worker.js'),
  );
  return result.resolvedExecutor;
}
