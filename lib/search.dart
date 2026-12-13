import 'package:lists/variables.dart';

/// A list that matches a search, with the positions of its matching items.
class SearchGroup {
  final OneList list;
  final int index; // in the lists, or in Recently Deleted when [deleted]
  final bool deleted;
  final bool titleMatches;
  final List<int> items;

  SearchGroup(this.list, this.index, this.deleted, this.titleMatches, this.items);
}

const _plain = {
  'a': 'àáâãäåā', 'c': 'çć', 'e': 'èéêëē', 'i': 'ìíîïī', 'n': 'ñ',
  'o': 'òóôõöøō', 'u': 'ùúûüū', 'y': 'ýÿ', "'": '‘’', '"': '“”',
};
final _fold = {
  for (final e in _plain.entries)
    for (final c in e.value.split('')) c: e.key,
};

/// Lower case without accents, so that "cafe" finds "Café". Keeps the length
/// of Latin text, so that a match can be shown in the original.
String foldForSearch(String text) =>
    text.toLowerCase().split('').map((c) => _fold[c] ?? c).join();

/// Lists whose title or items contain [query]: the lists first, then
/// Recently Deleted.
List<SearchGroup> searchLists(List<dynamic> lists, List<dynamic> deletedLists, String query) {
  final q = foldForSearch(query.trim());
  if (q.isEmpty) return [];

  final groups = <SearchGroup>[];
  void searchIn(List<dynamic> source, bool deleted) {
    for (var i = 0; i < source.length; i++) {
      final list = source[i] as OneList;
      final items = [
        for (var j = 0; j < list.items.length; j++)
          if (foldForSearch(list.items[j] as String).contains(q)) j
      ];
      final titleMatches = foldForSearch(list.title).contains(q);
      if (titleMatches || items.isNotEmpty) {
        groups.add(SearchGroup(list, i, deleted, titleMatches, items));
      }
    }
  }

  searchIn(lists, false);
  searchIn(deletedLists, true);
  return groups;
}
