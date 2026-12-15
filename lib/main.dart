import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'services/habit_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(HabitTrackerApp(storage: HabitStorage()));
}

class HabitTrackerApp extends StatefulWidget {
  final HabitStorage storage;

  const HabitTrackerApp({super.key, required this.storage});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final saved = await widget.storage.loadIsDarkMode();
    if (!mounted) return;
    setState(() {
      _isDarkMode = saved;
    });
  }

  Future<void> _toggleTheme() async {
    final next = !_isDarkMode;
    setState(() {
      _isDarkMode = next;
    });
    await widget.storage.saveIsDarkMode(next);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jurnal Harian',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        storage: widget.storage,
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
