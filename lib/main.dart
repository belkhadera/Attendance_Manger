import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hive_service.dart';
import 'providers/app_theme_provider.dart';
import 'providers/classrooms_provider.dart';
import 'screens/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  final themeProvider = AppThemeProvider();
  await themeProvider.load();
  final classroomsProvider = ClassroomsProvider();
  await classroomsProvider.load();
  runApp(
    MyApp(themeProvider: themeProvider, classroomsProvider: classroomsProvider),
  );
}

class MyApp extends StatelessWidget {
  final AppThemeProvider themeProvider;
  final ClassroomsProvider classroomsProvider;
  const MyApp({
    super.key,
    required this.themeProvider,
    required this.classroomsProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppThemeProvider>.value(value: themeProvider),
        ChangeNotifierProvider<ClassroomsProvider>.value(
          value: classroomsProvider,
        ),
      ],
      child: Consumer<AppThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Student Attendance Tracker',
            themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.deepPurple,
              brightness: Brightness.light,
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
              ),
              cardTheme: CardThemeData(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorSchemeSeed: Colors.deepPurple,
              brightness: Brightness.dark,
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
              ),
              cardTheme: CardThemeData(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            home: const AppShell(),
          );
        },
      ),
    );
  }
}

// AppShell defined in /screens/app_shell.dart
