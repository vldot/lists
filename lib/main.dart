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
              onError: Color(0xffFF6532), error: Color(0xffFFEBD6),
              primary: Color(0xff7265EF), onPrimary: Colors.white,
              secondary: Color(0xFFE4E0FE), onSecondary: Color(0xff3B32AC),
              surface: Colors.white, onSurface: Colors.black,
              brightness: Brightness.light,
              primaryVariant: Color(0xffefb865), secondaryVariant: Color(0xff9cef65)
          ),
        fontFamily: GoogleFonts.workSans().fontFamily
      ),
        darkTheme: ThemeData(
            colorScheme: const ColorScheme(
                background: Color(0xff121212), onBackground: Colors.white,
                onError: Color(0xffFFB17C), error: Color(0xff2E1B14),
                primary: Color(0xffCAC2FD), onPrimary: Colors.black,
                secondary: Color(0xFF1E1C2D), onSecondary: Color(0xffADA3FA),
                surface: Color(0xff212121), onSurface: Colors.white,
                brightness: Brightness.dark,
                primaryVariant: Color(0xfffde7c2), secondaryVariant: Color(0xffd7fdc2)
            ),
            fontFamily: GoogleFonts.workSans().fontFamily
        ),
      home: const HomePage()
    );
  }
}