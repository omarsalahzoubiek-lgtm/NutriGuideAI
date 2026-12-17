import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_key_store.dart';
import 'database_opener.dart';

Future<QueryExecutor> openConnection(DatabaseKeyStore keys) async {
  final directory = await getApplicationDocumentsDirectory();
  final file = File(p.join(directory.path, 'nutriguide.sqlite'));
  return openEncryptedExecutor(file: file, keys: keys);
}
