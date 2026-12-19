import 'dart:async';

import 'package:facility_management/data/database/database_helper.dart';
import 'package:facility_management/services/secure_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

class _FakeDatabase implements Database {
  bool _isOpen = true;

  @override
  bool get isOpen => _isOpen;

  @override
  Future<void> close() async {
    _isOpen = false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('concurrent database requests share one open operation', () async {
    final opening = Completer<Database>();
    var openCount = 0;
    final helper = DatabaseHelper(
      secureStorage: SecureStorageService(),
      databaseOpener: () {
        openCount++;
        return opening.future;
      },
    );

    final firstRequest = helper.database;
    final secondRequest = helper.database;
    expect(openCount, 1);

    final database = _FakeDatabase();
    opening.complete(database);

    expect(await firstRequest, same(database));
    expect(await secondRequest, same(database));
    expect(await helper.database, same(database));
  });
}
