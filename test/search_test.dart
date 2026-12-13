import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:lists/search.dart';
import 'package:lists/variables.dart';
import 'package:lists/widgets/list_view.dart';
import 'package:lists/widgets/title_card.dart';
import 'package:provider/provider.dart';

void main() {
  late Directory dir;
  late MyLists myLists;

  setUpAll(() => Hive.registerAdapter(OneListAdapter()));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lists_search_test');
    Hive.init(dir.path);
    // In memory: writes to disk never finish inside a widget test
    await Hive.openBox<List<dynamic>>('listsBox', bytes: Uint8List(0));
    myLists = MyLists();
    myLists.createList('Shopping');
    for (final item in ['Eggs', 'Café beans', 'Bread']) {
      myLists.addItem(item);
    }
    myLists.createList('Movies');
    for (var i = 1; i <= 40; i++) {
      myLists.addItem('Movie $i');
    }
    myLists.addItem('Dune: Part Two');
    myLists.createList('Books');
    myLists.addItem('Don’t Make Me Think');
    myLists.createList('Old');
    myLists.addItem('Dune Messiah');
    myLists.deleteList(3);
    myLists.changeList(0);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  List<String> found(String query) => [
        for (final g in searchLists(myLists.severalLists, myLists.deletedLists, query))
          '${g.deleted ? 'deleted ' : ''}${g.list.title}'
              '${g.titleMatches ? ' (title)' : ''}: ${g.items.join(',')}'
      ];

  test('finds items in every list, ignoring case and accents', () {
    expect(found('cafe'), ['Shopping: 1']);
    expect(found('EGGS'), ['Shopping: 0']);
    expect(found("don't"), ['Books: 0']);
  });

  test('finds list titles, and Recently Deleted comes last', () {
    expect(found('dune'), ['Movies: 40', 'deleted Old: 0']);
    expect(found('shop'), ['Shopping (title): ']);
  });

  test('an empty search finds nothing', () {
    expect(found('  '), isEmpty);
    expect(found('zzz'), isEmpty);
  });

  testWidgets('a result opens its list and points out the item', (tester) async {
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: myLists,
      child: MaterialApp(
        home: Scaffold(
          body: Column(children: [TitleCard(), Expanded(child: ItemsList())]),
        ),
      ),
    ));

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pumpAndSettle();
    expect(find.text('In Recently Deleted'), findsOneWidget);

    await tester.tap(find.textContaining('Part Two'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(myLists.activeList, 1);
    // Far down the list, so it had to scroll there
    expect(find.text('Dune: Part Two'), findsOneWidget);
    expect(tester.getRect(find.text('Dune: Part Two')).bottom,
        lessThan(tester.view.physicalSize.height / tester.view.devicePixelRatio));

    await tester.pumpAndSettle(const Duration(seconds: 2));
  });
}
