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
              background: Color(0xffffffff), onBackground: Color(0xFF212121),
              onError: Color(0xfffa7887), error: Colors.white,
              primary: Color(0xffE9EAFF), onPrimary: Color(0xff8189FF),
              secondary: Color(0xfffffcd6), onSecondary: Color(0xFF000000),
              surface: Color(0xFFF5F5F5), onSurface: Color(0xFFBFBFBF),
              brightness: Brightness.light,
              primaryVariant: Color(0xffE9EAFF), secondaryVariant: Color(0xffD9E8FB)
          ),
          fontFamily: "Rubik"
      ),
        darkTheme: ThemeData(
            colorScheme: const ColorScheme(
                background: Color(0xff121212), onBackground: Colors.white,
                onError: Color(0xff804440), error: Color(0xffFBDBD9),
                primary: Color(0xff22232E), onPrimary: Color(0xff7E82D0),
                secondary: Color(0xfffffcd6), onSecondary: Color(0xFF000000),
                surface: Color(0xff2A2A2A), onSurface: Color(0xffB5BCC6),
                brightness: Brightness.dark,
                primaryVariant: Color(0xff22232E), secondaryVariant: Color(0xffD9E8FB)
            ),
            fontFamily: "Rubik"
        ),
      home: const HomePage()
    );
  }
}