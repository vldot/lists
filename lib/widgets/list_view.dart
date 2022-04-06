import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lists/variables.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:ionicons/ionicons.dart';

class ItemsList extends StatelessWidget {
  ItemsList({Key? key}) : super(key: key);

  String _txt = "";

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLists>(
      builder: (context, myLists, child) {
        var box = Hive.box<List<dynamic>>("listsBox");
        myLists.severalLists = box.get("lists")?? [];
        return myLists.severalLists.isEmpty? GestureDetector(
            onTap: () {
              MyLists().get();
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                  backgroundColor: Theme.of(context).colorScheme.background,
                  title: const Text(""),
                  content: TextField(
                    autofocus: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(100), borderSide: BorderSide.none),
                      filled: true, fillColor: Theme.of(context).colorScheme.surface,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (txt) {_txt=txt;},
                  ),
                  actions: [CupertinoDialogAction(
                        child: const Text("OK"), isDefaultAction: true,
                        onPressed: () {if(_txt != "") {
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
            child: Icon(Ionicons.add_circle_outline, size: 128, color: Theme.of(context).colorScheme.primary)
        )
        : myLists.severalLists[myLists.activeList].items.isEmpty?
            Center(
              child: Container(
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: Theme.of(context).colorScheme.onBackground.withOpacity(.05)
                ),
                  child: Icon(Ionicons.documents_outline, size: 96, color: Theme.of(context).colorScheme.onBackground.withOpacity(.6),)
              ),
            )
            : ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: myLists.severalLists[myLists.activeList].items.length,
          itemBuilder: (BuildContext context, int index) {
            return Padding(
              key: UniqueKey(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Dismissible(
                key: Key(myLists.severalLists[myLists.activeList].items[index]),
                onDismissed: (direction) {
                  myLists.removeItem(index);
                },
                background: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Theme.of(context).colorScheme.error
                  ),
                  child: Row(
                    children: [
                      Icon(Ionicons.close_circle_outline, color: Theme.of(context).colorScheme.onError),
                      const SizedBox(width: 8,),
                      Expanded(child: Text("DELETE", style: TextStyle(color: Theme.of(context).colorScheme.onError, fontWeight: FontWeight.w600),)),
                    ],
                  ),
                ),
                secondaryBackground: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: Theme.of(context).colorScheme.error
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text("DELETE", textAlign: TextAlign.end, style: TextStyle(color: Theme.of(context).colorScheme.onError, fontWeight: FontWeight.w600))),
                      const SizedBox(width: 8,),
                      Icon(Ionicons.close_circle_outline, color: Theme.of(context).colorScheme.onError),
                    ],
                  ),
                ),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    children: [
                      Container(
                        margin: EdgeInsets.only(right: 12),
                        height: 8, width: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index.isEven? Theme.of(context).colorScheme.primaryVariant : Theme.of(context).colorScheme.secondaryVariant
                        ),
                      ),
                      Expanded(
                        child: Text(
                          myLists.severalLists[myLists.activeList].items[index],
                          style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onBackground),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        );
      }
    );
  }
}
