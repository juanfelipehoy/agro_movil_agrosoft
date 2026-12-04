import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/iot_service.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/home/screens/root_shell.dart';

class AgroMovilApp extends StatefulWidget {
  const AgroMovilApp({super.key});

  @override
  State<AgroMovilApp> createState() => _AgroMovilAppState();
}

class _AgroMovilAppState extends State<AgroMovilApp>
    with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  AppState? _appState;
  IotService? _iotService;
  bool _lastAuth = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appState = context.read<AppState>();
    _iotService = context.read<IotService>();
    _lastAuth = _appState?.isAuthenticated ?? false;
    _appState?.addListener(_handleAuthChange);
  }

  @override
  void dispose() {
    _appState?.removeListener(_handleAuthChange);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _handleAuthChange() {
    final auth = _appState?.isAuthenticated ?? false;
    if (auth == _lastAuth) return;
    _lastAuth = auth;
    if (!auth) unawaited(_iotService?.disconnect());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = _navigatorKey.currentState;
      if (nav == null) return;
      nav.popUntil((route) => route.isFirst);
      if (!auth) {
        final notice = _appState?.consumeSessionNotice();
        if (notice != null) {
          ScaffoldMessenger.of(nav.context).showSnackBar(
            SnackBar(content: Text(notice)),
          );
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<AppState>().validateSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return MaterialApp(
      title: 'AgroMóvil',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: appState.themeMode,
      home: appState.initializing
          ? const SplashScreen()
          : !appState.isAuthenticated
              ? const LoginScreen()
              : const RootShell(),
    );
  }
}
