import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme.dart';
import 'screens/design_demo_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EstateValApp());
}

class EstateValApp extends StatefulWidget {
  const EstateValApp({super.key});

  @override
  State<EstateValApp> createState() => _EstateValAppState();
}

class _EstateValAppState extends State<EstateValApp> {
  // Week 1: theme is kept in memory only. Week 6 moves this into AppState
  // + Settings so it survives restarts.
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() => setState(() {
        _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EstateVal PK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _mode,
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
          child: child!,
        );
      },
      home: DesignDemoScreen(onToggleTheme: _toggleTheme),
    );
  }
}
