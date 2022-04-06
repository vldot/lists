import 'package:flutter/material.dart';
import 'package:lists/home.dart';
import 'package:provider/provider.dart';
import 'package:lists/variables.dart';
import 'package:google_fonts/google_fonts.dart';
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
              background: Color(0xffFBFCFF), onBackground: Colors.black,
              onError: Color(0xff804440), error: Color(0xffFBDBD9),
              primary: Color(0xffD9E8FB), onPrimary: Color(0xff0A2F5E),
              secondary: Color(0xFFABCCF6), onSecondary: Color(0xFFABCCF6),
              surface: Color(0xFFEAF2FD), onSurface: Color(0xff5E6165),
              brightness: Brightness.light,
              primaryVariant: Color(0xffFBD9E8), secondaryVariant: Color(0xffE8FBD9)
          ),
        fontFamily: GoogleFonts.rubik().fontFamily
      ),
        darkTheme: ThemeData(
            colorScheme: const ColorScheme(
                background: Color(0xff121212), onBackground: Colors.white,
                onError: Color(0xff804440), error: Color(0xffFBDBD9),
                primary: Color(0xffD9E8FB), onPrimary: Color(0xff0A2F5E),
                secondary: Color(0xffD9E8FB), onSecondary: Color(0xffD9E8FB),
                surface: Color(0xff051932), onSurface: Color(0xffB5BCC6),
                brightness: Brightness.dark,
                primaryVariant: Color(0xffFBD9E8), secondaryVariant: Color(0xffE8FBD9)
            ),
            fontFamily: GoogleFonts.rubik().fontFamily
        ),
      home: const HomePage()
    );
  }
}