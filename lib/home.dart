import 'package:flutter/material.dart';
import 'package:lists/settings_page.dart';
import 'package:lists/variables.dart';
import 'package:lists/widgets/title_card.dart';
import 'package:lists/widgets/list_view.dart';
import 'package:lists/widgets/add_bar.dart';
import 'package:provider/provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:ionicons/ionicons.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _txt = "";


  @override
  Widget build(BuildContext context) {
          return Scaffold(
            backgroundColor: Theme.of(context).colorScheme.background,
            body: SafeArea(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(borderRadius))),
                          backgroundColor: Theme.of(context).colorScheme.background,
                            context: context,
                            builder: (builder) {
                              return SizedBox(
                                child: Consumer<MyLists>(
                                  builder: (context, myLists, child) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 20),
                                      child: Stack(
                                        children: [
                                          Column(
                                            children: [
                                              Expanded(
                                                    child: ListView.builder(
                                                      itemCount: myLists.severalLists.length,
                                                      itemBuilder: (BuildContext context, int index) {
                                                          return Row(
                                                            children: [
                                                              Padding(
                                                                padding: const EdgeInsets.only(left: 20),
                                                                child: GestureDetector(
                                                                  onTap: () {
                                                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                                                      content: Text("Long press to delete"),
                                                                    ));
                                                                  },
                                                                  onLongPress: () {
                                                                    myLists.deleteList(index);
                                                                  },
                                                                  child: Icon(Ionicons.remove_circle_outline, color: Theme.of(context).colorScheme.error, size: 24),
                                                                ),
                                                              ),
                                                              Expanded(
                                                                child: GestureDetector(
                                                                  onTap: () {
                                                                    myLists.changeList(index);
                                                                    Navigator.pop(context);
                                                                  },
                                                                  child: Container(
                                                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                                                    child: Text(
                                                                        myLists.severalLists[index].title,
                                                                        style: TextStyle(fontSize: 20, fontWeight: index == myLists.activeList? FontWeight.w800 : FontWeight.w400
                                                                          , color: index == myLists.activeList? Theme.of(context).colorScheme.onBackground : Theme.of(context).colorScheme.onBackground.withOpacity(.5)
                                                                        ),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          );
                                                        }
                                                    ),
                                                  ),
                                              const Divider(),
                                              GestureDetector(
                                                onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (_) => AlertDialog(
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
                                                        backgroundColor: Theme.of(context).colorScheme.background,
                                                        title: const Text(""),
                                                        content: TextField(
                                                          autofocus: true,
                                                          decoration: InputDecoration(
                                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(borderRadius), borderSide: BorderSide.none),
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
                                                          )
                                                        ],
                                                      ),
                                                    );
                                                  },
                                                child: Container(
                                                  width: MediaQuery.of(context).size.width,
                                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                                  child: Row(
                                                    children: [
                                                      Icon(Ionicons.add_circle, color: Theme.of(context).colorScheme.secondary),
                                                      Text(
                                                          " Add a new list",
                                                          style: TextStyle(fontSize: 20, color: Theme.of(context).colorScheme.secondary, fontWeight: FontWeight.w600),
                                                      ),
                                                    ],
                                                  )
                                                ),
                                              )
                                            ],
                                          ),
                                          Positioned(
                                            child: GestureDetector(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(builder: (context) => const SettingsPage()),
                                                );
                                              },
                                              child: Icon(Ionicons.information_circle_outline, size: 36, color: Theme.of(context).colorScheme.secondary,),
                                            ),
                                            top: 0, right: 20,
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                ),
                              );
                            }
                        );
                      },
                      child: const TitleCard()
                    ),
                    Expanded(child: ItemsList()
                    ),
                    AddBar()
                  ],
                )
            ),
          );
  }
}
