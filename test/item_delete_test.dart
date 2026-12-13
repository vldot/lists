import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lists/variables.dart';
import 'package:lists/widgets/list_view.dart';
import 'package:provider/provider.dart';

void main() {
  late Directory dir;
  late MyLists myLists;

  setUpAll(() => Hive.registerAdapter(OneListAdapter()));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lists_widget_test');
    Hive.init(dir.path);
    // In memory: writes to disk never finish inside a widget test
    await Hive.openBox<List<dynamic>>('listsBox', bytes: Uint8List(0));
    myLists = MyLists();
    myLists.createList('Shopping');
    for (final item in ['eggs', 'milk', 'eggs']) {
      myLists.addItem(item);
    }
    myLists.checkItem(0); // the first "eggs" is ticked
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> showList(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: myLists,
      child: MaterialApp(
        home: Scaffold(body: Column(children: [Expanded(child: ItemsList())])),
      ),
    ));
  }

  /// The items of the open list, with "+" after ticked ones.
  List<String> items() {
    final list = myLists.severalLists[myLists.activeList] as OneList;
    return [
      for (var i = 0; i < list.items.length; i++)
        '${list.items[i]}${list.checks[i] ? '+' : ''}'
    ];
  }

  Future<void> swipe(WidgetTester tester, Finder item) async {
    await tester.drag(item, const Offset(-600, 0));
    await tester.pumpAndSettle();
    if (find.text('Delete').evaluate().isNotEmpty) {
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('swiping deletes the swiped item, even when another has the same text',
      (tester) async {
    await showList(tester);
    await swipe(tester, find.text('eggs').last);

    expect(items(), ['eggs+', 'milk']);
    expect(find.text('eggs'), findsOneWidget);
  });

  testWidgets('undo puts the item back where it was, ticked or not', (tester) async {
    await showList(tester);
    await swipe(tester, find.text('eggs').first);
    expect(items(), ['milk', 'eggs']);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(items(), ['eggs+', 'milk', 'eggs']);
  });

  testWidgets('undo still works after other changes to the list', (tester) async {
    await showList(tester);
    await swipe(tester, find.text('milk'));
    myLists.addItem('bread');
    await tester.pumpAndSettle();

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(items(), ['eggs+', 'milk', 'eggs', 'bread']);
  });
}
