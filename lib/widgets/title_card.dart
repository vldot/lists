import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lists/variables.dart';
import 'package:provider/provider.dart';
import 'package:hive/hive.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:ionicons/ionicons.dart';

class TitleCard extends StatelessWidget {
  const TitleCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLists>(builder: (context, myLists, child) {
      var box = Hive.box<List<dynamic>>("listsBox");
      myLists.severalLists = box.get("lists") ?? [];
      return myLists.severalLists.isEmpty
          ? Container()
          : Padding(
            padding: const EdgeInsets.all(20.0),
            child: PhysicalModel(
              elevation: 2, color: Colors.transparent, borderRadius: BorderRadius.circular(borderRadius),
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          width: MediaQuery.of(context).size.width - 80,
                          height: 48,
                          child: Center(
                            child: AutoSizeText(
                              myLists.severalLists[myLists.activeList].title,
                              style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                  letterSpacing: 1.2),
                              overflow: TextOverflow.fade,
                              maxLines: 2,
                              maxFontSize: 36,
                              minFontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Ionicons.caret_down_circle,
                        size: 24,
                        color: Theme.of(context)
                            .colorScheme
                            .onPrimary
                            .withOpacity(.85),
                      )
                    ],
                  ),
                ),
            ),
          );
    });
  }
}
