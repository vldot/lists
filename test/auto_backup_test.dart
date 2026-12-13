import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lists/auto_backup.dart';
import 'package:lists/backup.dart';
import 'package:lists/variables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late MyLists lists;
  late AutoBackup backup;
  late List<String> saved;
  late bool fail;

  setUpAll(() => Hive.registerAdapter(OneListAdapter()));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lists_test');
    Hive.init(dir.path);
    await Hive.openBox<List<dynamic>>('listsBox');
    await Hive.openBox('backup_settings');
    saved = [];
    fail = false;
    lists = MyLists();
    backup = AutoBackup(lists, save: (content) async {
      if (fail) throw Exception('disk full');
      saved.add(content);
    });
  });

  tearDown(() async {
    backup.dispose();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> leaveApp() async {
    backup.didChangeAppLifecycleState(AppLifecycleState.paused);
    await Future.delayed(const Duration(milliseconds: 100));
  }

  test('changes are saved on leaving the app, and only once', () async {
    lists.createList('A');
    await leaveApp();
    await leaveApp();
    expect(saved.length, 1);
    expect(decodeBackup(saved[0]).lists[0].title, 'A');
    expect(backup.lastBackup, isNotNull);

    lists.addItem('x');
    await leaveApp();
    expect(saved.length, 2);
    expect(decodeBackup(saved[1]).lists[0].items, ['x']);
  });

  test('an empty app is never backed up', () async {
    await leaveApp();
    expect(await backup.backUp(), false);
    expect(saved, isEmpty);
  });

  test('a failed backup is retried', () async {
    lists.createList('A');
    fail = true;
    await leaveApp();
    expect(backup.lastFailed, true);
    expect(backup.lastBackup, isNull);

    fail = false;
    await leaveApp();
    expect(saved.length, 1);
    expect(backup.lastFailed, false);
  });
}
