import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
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

  void get() {
    severalLists = box.get("lists") ?? [];
    deletedLists = box.get("deletedLists") ?? [];
    // Clean up old deleted lists (older than 30 days)
    _cleanupOldDeletedLists();
    print("ok");
  }

  void _cleanupOldDeletedLists() {
    final thirtyDaysAgo = DateTime.now().subtract(Duration(days: 30));
    deletedLists.removeWhere((list) =>
    list.deletedAt != null && list.deletedAt!.isBefore(thirtyDaysAgo)
    );
    box.put("deletedLists", deletedLists);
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

      // Adjust active list index
      if(activeList == i) {activeList = 0;}
      if(activeList >= severalLists.length) {activeList = 0;}

      notifyListeners();
      box.put("lists", severalLists);
      box.put("deletedLists", deletedLists);
    }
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