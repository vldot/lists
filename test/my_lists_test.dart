import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lists/backup.dart';
import 'package:lists/variables.dart';

void main() {
  late Directory dir;

  Future<void> openBox() async {
    Hive.init(dir.path);
    await Hive.openBox<List<dynamic>>('listsBox');
  }

  /// Closes storage and reads it again, as when the app is restarted.
  Future<MyLists> restart() async {
    await Hive.close();
    await openBox();
    return MyLists();
  }

  setUpAll(() => Hive.registerAdapter(OneListAdapter()));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lists_test');
    await openBox();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  List<String> titles(List<dynamic> lists) =>
      lists.map((l) => (l as OneList).title).toList();

  test('deleting after a restart keeps previously deleted lists', () async {
    var lists = MyLists()
      ..createList('A')
      ..createList('B')
      ..deleteList(0);

    lists = await restart();
    lists.deleteList(0);
    lists = await restart();

    expect(titles(lists.deletedLists), ['A', 'B']);
  });

  test('lists deleted over 30 days ago are removed on load', () async {
    var lists = MyLists()
      ..createList('old')
      ..createList('recent')
      ..deleteList(0)
      ..deleteList(0);
    lists.deletedLists[0].deletedAt =
        DateTime.now().subtract(const Duration(days: 31));
    await lists.box.put('deletedLists', lists.deletedLists);

    lists = await restart();
    expect(titles(lists.deletedLists), ['recent']);
  });

  test('deleting a list before the open one keeps it open', () {
    final lists = MyLists()
      ..createList('A')
      ..createList('B')
      ..createList('C')
      ..changeList(1)
      ..deleteList(0);
    expect(lists.severalLists[lists.activeList].title, 'B');
  });

  test('a backup restores everything into an empty app', () async {
    final source = MyLists()
      ..createList('Groceries')
      ..addItem('Milk')
      ..addItem('Eggs ✓')
      ..checkItem(1)
      ..createList('Gone')
      ..deleteList(1);
    final json = source.exportBackup();
    await source.box.clear();

    var lists = await restart();
    expect(lists.severalLists, isEmpty);
    expect(lists.importBackup(json), 2);

    lists = await restart();
    expect(titles(lists.severalLists), ['Groceries']);
    expect(lists.severalLists[0].items, ['Milk', 'Eggs ✓']);
    expect(lists.severalLists[0].checks, [false, true]);
    expect(titles(lists.deletedLists), ['Gone']);
    expect(lists.deletedLists[0].deletedAt, isNotNull);
  });

  test('importing twice, or after a restart, adds nothing', () async {
    var lists = MyLists()
      ..createList('A')
      ..addItem('x');
    final json = lists.exportBackup();
    expect(lists.importBackup(json), 0);
    lists = await restart();
    expect(lists.importBackup(json), 0);
  });

  test('importing an older copy never changes the current list', () {
    final lists = MyLists()
      ..createList('A')
      ..addItem('x');
    final json = lists.exportBackup();
    lists.addItem('y');

    expect(lists.importBackup(json), 1);
    expect(lists.severalLists[0].items, ['x', 'y']);
    expect(lists.severalLists[1].items, ['x']);
  });

  test('single-list export files can be imported', () {
    final lists = MyLists();
    expect(
      lists.importBackup('{"title":"T","created":"2026-03-17T10:00:00.000",'
          '"items":[{"text":"a","checked":true}],"appVersion":"1.5.0"}'),
      1,
    );
    expect(lists.severalLists[0].checks, [true]);
  });

  test('special characters survive a picked file', () async {
    final lists = MyLists()
      ..createList('Café')
      ..addItem('don’t — 日本 🎉');
    // How the Android file picker returns a file
    final file = XFile.fromData(utf8.encode(lists.exportBackup()));
    final backup = decodeBackup(await readBackupFile(file));
    expect(backup.lists[0].title, 'Café');
    expect(backup.lists[0].items, ['don’t — 日本 🎉']);
  });

  test('invalid files are rejected without changing anything', () {
    final lists = MyLists()..createList('A');
    const good = '{"title":"G","created":"2026-03-17T10:00:00.000","items":[]}';
    for (final bad in [
      '',
      'hello',
      '[]',
      '{}',
      '{"format":"lists-backup","version":99,"lists":[],"deletedLists":[]}',
      '{"format":"lists-backup","version":1,"lists":[$good,{"title":1}],"deletedLists":[]}',
      '{"title":"T","created":"not a date","items":[]}',
    ]) {
      expect(() => lists.importBackup(bad), throwsFormatException, reason: bad);
    }
    expect(titles(lists.severalLists), ['A']);
  });

  group('undo deleting a list', () {
    late MyLists myLists;
    late OneList b;

    setUp(() {
      myLists = MyLists();
      for (final title in ['A', 'B', 'C']) {
        myLists.createList(title);
      }
      b = myLists.severalLists[1] as OneList;
    });

    test('puts the open list back in place, still open, and saves it', () async {
      myLists.changeList(1);
      myLists.deleteList(1);
      myLists.undoDeleteList(b, 1, true);

      expect(titles(myLists.severalLists), ['A', 'B', 'C']);
      expect(myLists.activeList, 1);
      expect(b.deletedAt, isNull);
      expect(myLists.deletedLists, isEmpty);
      final restarted = await restart();
      expect(titles(restarted.severalLists), ['A', 'B', 'C']);
      expect(restarted.deletedLists, isEmpty);
    });

    test('keeps another open list open', () {
      myLists.changeList(2);
      myLists.deleteList(1);
      myLists.undoDeleteList(b, 1, false);

      expect(titles(myLists.severalLists), ['A', 'B', 'C']);
      expect(myLists.activeList, 2);
    });

    test('does nothing once the list was restored or deleted for good', () {
      myLists.deleteList(1);
      myLists.restoreList(0);
      myLists.undoDeleteList(b, 1, false);
      expect(titles(myLists.severalLists), ['A', 'C', 'B']);

      myLists.deleteList(2);
      myLists.permanentlyDeleteList(0);
      myLists.undoDeleteList(b, 1, false);
      expect(titles(myLists.severalLists), ['A', 'C']);
    });
  });
}
