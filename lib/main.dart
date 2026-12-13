import 'package:flutter/material.dart';
import 'package:lists/auto_backup.dart';
import 'package:lists/home.dart';
import 'package:provider/provider.dart';
import 'package:lists/variables.dart';
import 'package:lists/theme_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  await Hive.initFlutter();
  Hive.registerAdapter(OneListAdapter());

  await Hive.openBox<List<dynamic>>('listsBox');
  await Hive.openBox('backup_settings');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MyLists>(
          create: (context) => MyLists(),
        ),
        ChangeNotifierProvider<AutoBackup>(
          lazy: false,
          create: (context) => AutoBackup(context.read<MyLists>()),
        ),
        ChangeNotifierProvider<ThemeProvider>(
          create: (context) => ThemeProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: ThemeData(
            colorScheme: const ColorScheme(
              surface: Color(0xffF7F9FF),
              onSurface: Color(0xFF00005F),
              onError: Colors.white,
              error: Color(0xfffa7887),
              primary: Color(0xff668EE3),
              onPrimary: Color(0xffF6F5FC),
              surfaceVariant: Color(0xFFFFFFFF),
              onSurfaceVariant: Color(0xFF00005F),
              secondary: Color(0xffF3F3F3),
              onSecondary: Color(0xffBFBFBF),
              brightness: Brightness.light,
              primaryContainer: Color(0xffF7F9FF),
              secondaryContainer: Color(0xffEAEFFF),
            ),
            fontFamily: "Rubik",
          ),
          darkTheme: ThemeData(
            colorScheme: const ColorScheme(
              surface: Color(0xff000000),
              onSurface: Color(0xFFF7F9FF),
              onError: Colors.white,
              error: Color(0xfffa7887),
              primary: Color(0xffC2D5FE),
              onPrimary: Color(0xFF00005F),
              secondary: Color(0xff000000),
              onSecondary: Color(0xff808080),
              surfaceVariant: Color(0xff161616),
              onSurfaceVariant: Color(0xffF7F9FF),
              brightness: Brightness.dark,
              primaryContainer: Color(0xff07132D),
              secondaryContainer: Color(0xff07132D),
            ),
            fontFamily: "Rubik",
          ),
          home: const HomePage(),
        );
      },
    );
  }
}