import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/main_scaffold.dart';

class AgroMovilApp extends StatelessWidget {
  const AgroMovilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroMóvil',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const MainScaffold(),
    );
  }
}
