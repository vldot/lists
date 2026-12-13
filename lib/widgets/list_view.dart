import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lists/variables.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ItemsList extends StatefulWidget {
  ItemsList({Key? key}) : super(key: key);

  @override
  State<ItemsList> createState() => _ItemsListState();
}

class _ItemsListState extends State<ItemsList> {
  String _txt = "";
  final _scroll = ScrollController();
  final _flashKey = GlobalKey();
  int? _flash; // the item pointed out after a search
  Timer? _flashTimer;

  @override
  void dispose() {
    _flashTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _pointOut(int item) {
    _flash = item;
    _flashTimer?.cancel();
    _flashTimer = Timer(Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _flash = null);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(item));
  }

  /// Scrolls to the pointed out item. Items far down aren't built yet, so it
  /// first jumps near the item.
  void _reveal(int item, {bool retry = true}) {
    final context = _flashKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(context,
          alignment: 0.3, duration: Duration(milliseconds: 250));
    } else if (retry && _scroll.hasClients) {
      _scroll.jumpTo((item * 48.0).clamp(0.0, _scroll.position.maxScrollExtent));
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _reveal(item, retry: false));
    }
  }

  Future<void> _exportList(BuildContext context, MyLists myLists, int listIndex) async {
    try {
      final list = myLists.severalLists[listIndex];

      // Create export data structure
      final exportData = {
        'title': list.title,
        'created': list.created.toIso8601String(),
        'items': List.generate(list.items.length, (index) => {
          'text': list.items[index],
          'checked': list.checks[index],
        }),
        'exportedAt': DateTime.now().toIso8601String(),
        'appVersion': '1.5.0',
      };

      // Convert to JSON
      final jsonString = JsonEncoder.withIndent('  ').convert(exportData);

      // Create filename with timestamp
      final timestamp = DateTime.now();
      final dateStr = '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
      final timeStr = '${timestamp.hour.toString().padLeft(2, '0')}-${timestamp.minute.toString().padLeft(2, '0')}';
      final safeTitle = list.title.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');
      final filename = '${safeTitle}_${dateStr}_$timeStr.json';

      // Get temporary directory for sharing
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/$filename');

      // Write JSON to file
      await file.writeAsString(jsonString);

      // Share the file using device's native share
      await Share.shareXFiles(
        [XFile(file.path)],
        text: list.title,
      );

    } catch (e) {
      // Show simple error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sharing failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showListOptionsBottomSheet(BuildContext context, MyLists myLists, int index) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadius)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return Container(
          padding: EdgeInsets.all(borderRadius),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: borderRadius),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // List title
              Text(
                myLists.severalLists[index].title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: borderRadius),

              // Edit option
              ListTile(
                leading: Icon(Ionicons.pencil_outline),
                title: Text('Edit'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  // Show edit dialog
                  String _txt = myLists.severalLists[index].title;
                  showDialog(
                    context: context,
                    builder: (BuildContext dialogContext) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(borderRadius)),
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        title: const Text("Edit list title"),
                        content: TextFormField(
                          initialValue: _txt,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(borderRadius),
                                borderSide: BorderSide.none),
                            filled: true,
                            fillColor: Theme.of(context).colorScheme.surfaceVariant,
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (txt) {
                            _txt = txt;
                          },
                        ),
                        actions: [
                          TextButton(
                            child: const Text("CANCEL"),
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                          ),
                          TextButton(
                            child: const Text("SAVE"),
                            onPressed: () {
                              myLists.editTitle(_txt, index);
                              Navigator.of(dialogContext).pop();
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              // Export option
              ListTile(
                leading: Icon(Ionicons.share_social_outline),
                title: Text('Share list'),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _exportList(context, myLists, index);
                },
              ),

              // Delete option
              ListTile(
                leading: Icon(Ionicons.trash_outline, color: Theme.of(context).colorScheme.error),
                title: Text('Delete', style: TextStyle(color: Theme.of(context).colorScheme.error)),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  final list = myLists.severalLists[index] as OneList;
                  final wasOpen = myLists.activeList == index;
                  myLists.deleteList(index);
                  final messenger = ScaffoldMessenger.of(context);
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(SnackBar(
                    content: Text('Deleted "${list.title}"',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    duration: Duration(seconds: 4),
                    action: SnackBarAction(
                      label: 'UNDO',
                      onPressed: () =>
                          myLists.undoDeleteList(list, index, wasOpen),
                    ),
                  ));
                },
              ),

              SizedBox(height: borderRadius),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLists>(builder: (context, myLists, child) {
      var box = Hive.box<List<dynamic>>("listsBox");
      myLists.severalLists = box.get("lists") ?? [];
      final highlight = myLists.highlightItem;
      if (highlight != null) {
        myLists.highlightItem = null;
        _pointOut(highlight);
      }
      return myLists.severalLists.isEmpty
          ? IconButton(
          iconSize: 128,
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(borderRadius)),
                backgroundColor: Theme.of(context).colorScheme.surface,
                title: const Text(""),
                content: TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(borderRadius),
                        borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceVariant,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (txt) {
                    _txt = txt;
                  },
                ),
                actions: [
                  TextButton(
                    child: const Text("OK"),
                    onPressed: () {
                      if (_txt != "") {
                        myLists.createList(_txt);
                        _txt = "";
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            );
          },
          icon: Icon(Ionicons.add_circle_outline,
              color: Theme.of(context).colorScheme.primary))
          : Column(
        children: [
          Divider(
            height: 0,
          ),
          Container(
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant),
            height: 100,
            padding: EdgeInsets.symmetric(
                horizontal: borderRadius, vertical: 20),
            child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: myLists.severalLists.length + 1,
                itemBuilder: (BuildContext context, int index) {
                  return index == myLists.severalLists.length
                      ? Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                    borderRadius)),
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surface,
                            title: const Text(""),
                            content: TextField(
                              autofocus: true,
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                    borderRadius:
                                    BorderRadius.circular(
                                        borderRadius),
                                    borderSide: BorderSide.none),
                                filled: true,
                                fillColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceVariant,
                              ),
                              textCapitalization:
                              TextCapitalization.sentences,
                              onChanged: (txt) {
                                _txt = txt;
                              },
                            ),
                            actions: [
                              TextButton(
                                child: const Text("OK"),
                                onPressed: () {
                                  if (_txt != "") {
                                    myLists.createList(_txt);
                                    _txt = "";
                                    Navigator.pop(context);
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.all(10),
                        backgroundColor:
                        Theme.of(context).colorScheme.secondary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                borderRadius)),
                      ),
                      child: Text(
                        "+",
                        style: TextStyle(
                            fontSize: 18,
                            color: Theme.of(context)
                                .colorScheme
                                .onSecondary),
                      ),
                    ),
                  )
                      : Padding(
                    padding: const EdgeInsets.all(8),
                    child: TextButton(
                      onLongPress: () {
                        _showListOptionsBottomSheet(context, myLists, index);
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.all(10),
                        backgroundColor: myLists.activeList == index
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context)
                            .colorScheme
                            .secondary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                borderRadius)),
                      ),
                      onPressed: () {
                        myLists.changeList(index);
                      },
                      child: Text(
                        myLists.severalLists[index].title,
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: myLists.activeList == index
                                ? FontWeight.w500
                                : FontWeight.w400,
                            color: myLists.activeList == index
                                ? Theme.of(context)
                                .colorScheme
                                .onPrimary
                                : Theme.of(context)
                                .colorScheme
                                .onSecondary),
                      ),
                    ),
                  );
                }),
          ),
          Divider(
            height: 0,
          ),
          myLists.severalLists[myLists.activeList].items.isEmpty
              ? Expanded(
            child: Center(
              child: Container(
                  padding: EdgeInsets.all(32),
                  decoration: BoxDecoration(
                      borderRadius:
                      BorderRadius.circular(borderRadius),
                      color: Theme.of(context).colorScheme.surfaceVariant),
                  child: Icon(
                    Ionicons.documents_outline,
                    size: 96,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )),
            ),
          )
              : Expanded(
            child: Container(
              margin: EdgeInsets.all(borderRadius),
              decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        offset: Offset(0, 1),
                        blurRadius: 1)
                  ],
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius:
                  BorderRadius.circular(borderRadius)),
              child: ListView.builder(
                  controller: _scroll,
                  padding:
                  EdgeInsets.symmetric(vertical: borderRadius),
                  itemCount: myLists
                      .severalLists[myLists.activeList]
                      .items
                      .length,
                  itemBuilder: (BuildContext context, int index) {
                    return Padding(
                      key: UniqueKey(),
                      padding: EdgeInsets.symmetric(horizontal: 0),
                      child: Dismissible(
                        key: Key(myLists
                            .severalLists[myLists.activeList]
                            .items[index]),
                        // Set dismissThresholds to require more swipe distance
                        dismissThresholds: {
                          DismissDirection.startToEnd: 0.7, // 70% swipe required
                          DismissDirection.endToStart: 0.7,  // 70% swipe required
                        },
                        onDismissed: (direction) {
                          final list = myLists.severalLists[myLists.activeList] as OneList;
                          final text = list.items[index] as String;
                          final checked = list.checks[index] as bool;
                          myLists.removeItem(index);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.hideCurrentSnackBar();
                          messenger.showSnackBar(SnackBar(
                            content: Text('Deleted "$text"',
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            duration: Duration(seconds: 4),
                            action: SnackBarAction(
                              label: 'UNDO',
                              onPressed: () =>
                                  myLists.restoreItem(list, index, text, checked),
                            ),
                          ));
                        },
                        background: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20),
                          decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .error),
                          child: Row(
                            children: [
                              Icon(Ionicons.close_circle_outline,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onError),
                              const SizedBox(
                                width: 8,
                              ),
                              Expanded(
                                  child: Text(
                                    "DELETE",
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onError,
                                        fontWeight: FontWeight.w600),
                                  )),
                            ],
                          ),
                        ),
                        secondaryBackground: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20),
                          decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .error),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text("DELETE",
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onError,
                                          fontWeight:
                                          FontWeight.w600))),
                              const SizedBox(
                                width: 8,
                              ),
                              Icon(Ionicons.close_circle_outline,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onError),
                            ],
                          ),
                        ),
                        child: AnimatedContainer(
                          key: index == _flash ? _flashKey : null,
                          duration: Duration(milliseconds: 300),
                          color: index == _flash
                              ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
                              : Colors.transparent,
                          child: TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                vertical: 6, horizontal: 6),
                          ),
                          onPressed: () {
                            myLists.checkItem(index);
                            HapticFeedback.selectionClick();
                          },
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (_) {
                                String _txt = myLists
                                    .severalLists[myLists.activeList].items[index];
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(
                                          borderRadius)),
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .surface,
                                  title: const Text(
                                      "Try editing the text"),
                                  content: TextFormField(
                                    initialValue: _txt,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(
                                          borderRadius:
                                          BorderRadius.circular(
                                              borderRadius),
                                          borderSide:
                                          BorderSide.none),
                                      filled: true,
                                      fillColor: Theme.of(context)
                                          .colorScheme
                                          .surfaceVariant,
                                    ),
                                    textCapitalization:
                                    TextCapitalization
                                        .sentences,
                                    onChanged: (txt) {
                                      _txt = txt;
                                    },
                                  ),
                                  actions: [
                                    TextButton(
                                      child: const Text("SAVE"),
                                      onPressed: () {
                                        myLists.editItem(
                                            _txt, myLists.activeList, index);
                                        Navigator.pop(context);
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                child: Icon(myLists
                                    .severalLists[
                                myLists.activeList]
                                    .checks[index]
                                    ? Ionicons.checkbox_outline : Ionicons.square_outline, size: 22),
                                margin: EdgeInsets.symmetric(
                                    horizontal: borderRadius,
                                    vertical: 8),
                              ),
                              Expanded(
                                child: AnimatedDefaultTextStyle(
                                  duration:
                                  Duration(milliseconds: 200),
                                  style: TextStyle(
                                      fontSize: 17,
                                      color: myLists
                                          .severalLists[myLists
                                          .activeList]
                                          .checks[index]
                                          ? Theme.of(context)
                                          .colorScheme
                                          .onSurface.withOpacity(.4)
                                          : Theme.of(context)
                                          .colorScheme
                                          .onSurface),
                                  child: Text(
                                    myLists
                                        .severalLists[
                                    myLists.activeList]
                                        .items[index],
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ),
                      ),
                    );
                  }),
            ),
          ),
        ],
      );
    });
  }
}