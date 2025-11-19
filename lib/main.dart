import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'logic/task_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YouDoApp());
}

class YouDoApp extends StatelessWidget {
  const YouDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()..initialize()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'YouDo',
        theme: _buildNeonTheme(bright: false),
        home: const HomeScreen(),
      ),
    );
  }

  ThemeData _buildNeonTheme({bool bright = false}) {
    const background = Color(0xFF050816);
    const surface = Color(0xFF0B1020);
    const primary = Color(0xFF00F6FF);
    const secondary = Color(0xFFFF3FD0);
    const tertiary = Color(0xFFB6FF3F);

    final base = bright ? ThemeData.light() : ThemeData.dark();

    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: bright ? Brightness.light : Brightness.dark,
        primary: primary,
        secondary: secondary,
        tertiary: tertiary,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: false,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Roboto',
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.black,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primary.withValues(alpha: 0.2),
        labelStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
