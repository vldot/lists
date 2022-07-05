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
      return Container(
        margin: EdgeInsets.symmetric(vertical: 30),
        child: Text(
          "TaskTask",
          style: TextStyle(
            color: Theme.of(context).colorScheme.onBackground,
            fontSize: 32,
            fontWeight: FontWeight.w300, letterSpacing: 1
          ),
        ),
      );
    });
  }
}
