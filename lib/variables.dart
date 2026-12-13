import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:lists/backup.dart';
part 'variables.g.dart';

double borderRadius = 16;

@HiveType(typeId: 0)
class OneList{
  @HiveField(0)
  late DateTime created = DateTime.now();
  @HiveField(1)
  late String title = "Title";
  @HiveField(2)
  late List items = [];
  @HiveField(3)
  late List checks = [];
  @HiveField(4)
  DateTime? deletedAt;

  OneList(this.title, this.items);
}

class MyLists extends ChangeNotifier{
  var box = Hive.box<List<dynamic>>('listsBox');
  List<dynamic> severalLists = [];
  List<dynamic> deletedLists = []; // New: store recently deleted lists
  int activeList = 0;
  /// An item to point out once its list is shown. Not saved.
  int? highlightItem;

  MyLists() {
    _load();
  }

  void _load() {
    severalLists = box.get("lists") ?? [];
    deletedLists = box.get("deletedLists") ?? [];
    // Clean up old deleted lists (older than 30 days)
    _cleanupOldDeletedLists();
  }

  void _cleanupOldDeletedLists() {
    final thirtyDaysAgo = DateTime.now().subtract(Duration(days: 30));
    final before = deletedLists.length;
    deletedLists.removeWhere((list) =>
    list.deletedAt != null && list.deletedAt!.isBefore(thirtyDaysAgo)
    );
    if (deletedLists.length != before) box.put("deletedLists", deletedLists);
  }

  void addItem(String txt) {
    if(txt !="") {severalLists[activeList].items.add(txt); severalLists[activeList].checks.add(false);}
    notifyListeners();
    box.put("lists", severalLists);
  }

  void removeItem(int i) {
    severalLists[activeList].items.removeAt(i);
    severalLists[activeList].checks.removeAt(i);
    notifyListeners();
    box.put("lists", severalLists);
  }

  /// Puts a deleted item back into [list], even if that list has been
  /// deleted or other items have changed since.
  void restoreItem(OneList list, int index, String text, bool checked) {
    final i = index.clamp(0, list.items.length);
    list.items.insert(i, text);
    list.checks.insert(i, checked);
    notifyListeners();
    box.put("lists", severalLists);
    box.put("deletedLists", deletedLists);
  }

  void checkItem(int i) {
    severalLists[activeList].checks[i] = !severalLists[activeList].checks[i];
    notifyListeners();
    box.put("lists", severalLists);
  }

  void changeList(int i) {
    activeList = i;
    notifyListeners();
    box.put("lists", severalLists);
  }

  /// Opens a list, pointing out one of its items if [item] is given.
  void openItem(int list, int? item) {
    if (list >= severalLists.length) return;
    activeList = list;
    highlightItem = item;
    notifyListeners();
  }

  void createList(String title) {
    severalLists.add(OneList(title, []));
    activeList = severalLists.length-1;
    notifyListeners();
    box.put("lists", severalLists);
  }

  // Modified: Move to recently deleted instead of permanent deletion
  void deleteList(int i) {
    if (i < severalLists.length) {
      OneList listToDelete = severalLists[i];
      listToDelete.deletedAt = DateTime.now();

      // Move to deleted lists
      deletedLists.add(listToDelete);
      severalLists.removeAt(i);

      // Keep the open list selected, unless it's the one being deleted
      if(activeList == i) {activeList = 0;}
      else if(i < activeList) {activeList--;}
      if(activeList >= severalLists.length) {activeList = 0;}

      notifyListeners();
      box.put("lists", severalLists);
      box.put("deletedLists", deletedLists);
    }
  }

  /// Puts a just-deleted list back where it was, unless it has been restored
  /// or deleted for good since.
  void undoDeleteList(OneList list, int index, bool wasOpen) {
    final deletedIndex = deletedLists.indexWhere((l) => identical(l, list));
    if (deletedIndex == -1) return;
    deletedLists.removeAt(deletedIndex);
    list.deletedAt = null;

    final i = index.clamp(0, severalLists.length);
    severalLists.insert(i, list);
    if (wasOpen) {activeList = i;}
    else if (i <= activeList && severalLists.length > 1) {activeList++;}

    notifyListeners();
    box.put("lists", severalLists);
    box.put("deletedLists", deletedLists);
  }

  // New: Permanently delete a list from recently deleted
  void permanentlyDeleteList(int deletedIndex) {
    if (deletedIndex < deletedLists.length) {
      deletedLists.removeAt(deletedIndex);
      notifyListeners();
      box.put("deletedLists", deletedLists);
    }
  }

  // New: Restore a list from recently deleted
  void restoreList(int deletedIndex) {
    if (deletedIndex < deletedLists.length) {
      OneList listToRestore = deletedLists[deletedIndex];
      listToRestore.deletedAt = null;

      severalLists.add(listToRestore);
      deletedLists.removeAt(deletedIndex);

      notifyListeners();
      box.put("lists", severalLists);
      box.put("deletedLists", deletedLists);
    }
  }

  // New: Clear all recently deleted lists
  void clearAllDeleted() {
    deletedLists.clear();
    notifyListeners();
    box.put("deletedLists", deletedLists);
  }

  String exportBackup() => encodeBackup(severalLists, deletedLists);

  /// Adds the lists of a backup to the current ones, and returns how many were
  /// added. Existing lists are never changed; identical ones are skipped.
  int importBackup(String source) {
    final backup = decodeBackup(source);
    final added = _addMissing(severalLists, backup.lists) +
        _addMissing(deletedLists, backup.deletedLists);
    if (added > 0) {
      notifyListeners();
      box.put("lists", severalLists);
      box.put("deletedLists", deletedLists);
    }
    return added;
  }

  int _addMissing(List<dynamic> target, List<OneList> imported) {
    int added = 0;
    for (final list in imported) {
      if (!target.any((existing) => _sameList(existing, list))) {
        target.add(list);
        added++;
      }
    }
    return added;
  }

  // Hive stores dates with millisecond precision
  bool _sameList(OneList a, OneList b) =>
      a.title == b.title &&
      a.created.millisecondsSinceEpoch == b.created.millisecondsSinceEpoch &&
      listEquals(a.items, b.items) &&
      listEquals(a.checks, b.checks);

  void editTitle(String new_title, int index) {
    severalLists[index].title = new_title;
    notifyListeners();
    box.put("lists", severalLists);
  }

  void editItem(String new_txt, int indexList, int indexItem) {
    severalLists[indexList].items[indexItem] = new_txt;
    notifyListeners();
    box.put("lists", severalLists);
  }
}