import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/word_entry_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  runApp(
    const ProviderScope(
      child: OneWordApp(),
    ),
  );
}

class OneWordApp extends StatelessWidget {
  const OneWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'One Word',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const WordEntryScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}