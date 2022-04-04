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
              background: Color(0xffFFFFFF), onBackground: Colors.black,
              onError: Color(0xff770A32), error: Color(0xffFEE4D7),
              primary: Color(0xffCD48AC), onPrimary: Colors.white,
              secondary: Color(0xFFFCDBE7), onSecondary: Color(0xff560D62),
              surface: Colors.white, onSurface: Colors.black,
              brightness: Brightness.light,
              primaryVariant: Color(0xff69cd48), secondaryVariant: Color(0xff48cdac)
          ),
        fontFamily: GoogleFonts.rubik().fontFamily
      ),
        darkTheme: ThemeData(
            colorScheme: const ColorScheme(
                background: Color(0xff121212), onBackground: Colors.white,
                onError: Color(0xffFEC3AF), error: Color(0xff2A101A),
                primary: Color(0xffFAB9D7), onPrimary: Colors.black,
                secondary: Color(0xFF2E262A), onSecondary: Color(0xffFCDBE7),
                surface: Color(0xff212121), onSurface: Colors.white,
                brightness: Brightness.dark,
                primaryVariant: Color(0xffb9fabb), secondaryVariant: Color(0xffb9f8fa)
            ),
            fontFamily: GoogleFonts.rubik().fontFamily
        ),
      home: const HomePage()
    );
  }
}