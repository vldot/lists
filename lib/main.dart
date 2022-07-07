import 'package:flutter/material.dart';
import 'package:lists/home.dart';
import 'package:provider/provider.dart';
import 'package:lists/variables.dart';
import 'package:hive_flutter/hive_flutter.dart';

void  main() async {

  await Hive.initFlutter();
  Hive.registerAdapter(OneListAdapter());
  await Hive.openBox<List<dynamic>>('listsBox');

  runApp(ChangeNotifierProvider<MyLists>(
    create: (context) => MyLists(),
    child: Builder(
      builder: (context) {
        return const MyApp();
      }
    ),
  )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          colorScheme: const ColorScheme(
              background: Color(0xffffffff), onBackground: Color(0xFF00005F),
              onError: Color(0xfffa7887), error: Colors.white,
              primary: Color(0xffE9EFFE), onPrimary: Color(0xff668EE3),
              secondary: Color(0xffE9EFFE), onSecondary: Color(0xff668EE3),
              surface: Color(0xFFECF0F9), onSurface: Color(0xFF11141A),
              brightness: Brightness.light,
              primaryVariant: Color(0xffF7F9FF), secondaryVariant: Color(0xffEAEFFF)
          ),
          fontFamily: "Rubik"
      ),
        darkTheme: ThemeData(
            colorScheme: const ColorScheme(
                background: Color(0xff121212), onBackground: Color(0xFFEAF0FF),
                onError: Color(0xff804440), error: Color(0xffFBDBD9),
                primary: Color(0xffEAF0FF), onPrimary: Color(0xff658EE2),
                secondary: Color(0xffEAF0FF), onSecondary: Color(0xff658EE2),
                surface: Color(0xff11141A), onSurface: Color(0xffECF0F9),
                brightness: Brightness.dark,
                primaryVariant: Color(0xff07132D), secondaryVariant: Color(0xff07132D)
            ),
            fontFamily: "Rubik"
        ),
      home: const HomePage()
    );
  }
}