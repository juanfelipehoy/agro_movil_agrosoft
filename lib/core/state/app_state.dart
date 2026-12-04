import 'dart:async';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../services/auth_service.dart';

class AppState extends ChangeNotifier {
  static AppState? instance;

  AppState() {
    instance = this;
  }

  AppUser? _user;
  String? _token;
  DateTime? _expiresAt;
  Timer? _sessionTimer;
  String? _sessionNotice;
  ThemeMode _themeMode = ThemeMode.dark;
  bool _initializing = true;
  String _iotIp = '192.168.4.1';
  String _iotPath = '/data';

  AppUser? get user => _user;
  String? get token => _token;
  DateTime? get sessionExpiresAt => _expiresAt;
  bool get initializing => _initializing;
  bool get isAuthenticated => _user != null;
  ThemeMode get themeMode => _themeMode;
  String get iotIp => _iotIp;
  String get iotPath => _iotPath;

  Future<void> init() async {
    final started = DateTime.now();
    try {
      await AuthService.ensureSeedUser();
      final settings = await DatabaseHelper.instance.allSettings();
      _themeMode = _parseTheme(settings['theme_mode']);
      _iotIp = settings['iot_ip'] ?? _iotIp;
      _iotPath = settings['iot_path'] ?? _iotPath;
      final storedToken = settings['session_token'];
      if (storedToken != null && storedToken.isNotEmpty) {
        final session = await AuthService.restoreSession(storedToken);
        if (session != null) {
          _user = session.user;
          _token = session.token;
          _expiresAt = session.expiresAt;
          _scheduleSessionExpiry();
        } else {
          await _clearSessionStorage();
        }
      }
    } catch (_) {
      _themeMode = ThemeMode.dark;
    }
    final elapsed = DateTime.now().difference(started).inMilliseconds;
    if (elapsed < 1500) {
      await Future.delayed(Duration(milliseconds: 1500 - elapsed));
    }
    _initializing = false;
    notifyListeners();
  }

  ThemeMode _parseTheme(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  String _themeValue(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  Future<String?> login(
    String email,
    String password, {
    bool remember = true,
  }) async {
    final result = await AuthService.login(
      email,
      password,
      remember: remember,
    );
    if (!result.ok) return result.error;
    await _applySession(
      result.user!,
      result.token!,
      result.expiresAt!,
      remember: remember,
    );
    return null;
  }

  Future<String?> register({
    required String nombre,
    required String email,
    required String password,
    String rol = 'Operador',
  }) async {
    final result = await AuthService.register(
      nombre: nombre,
      email: email,
      password: password,
      rol: rol,
    );
    if (!result.ok) return result.error;
    await _applySession(
      result.user!,
      result.token!,
      result.expiresAt!,
      remember: true,
    );
    return null;
  }

  Future<void> _applySession(
    AppUser user,
    String token,
    DateTime expiresAt, {
    required bool remember,
  }) async {
    _sessionTimer?.cancel();
    _user = user;
    _token = token;
    _expiresAt = expiresAt;
    _sessionNotice = null;
    if (remember) {
      await DatabaseHelper.instance.setSetting('session_token', token);
      await DatabaseHelper.instance.setSetting(
        'remember_user_id',
        '${user.id}',
      );
    } else {
      await DatabaseHelper.instance.setSetting('session_token', '');
      await DatabaseHelper.instance.setSetting('remember_user_id', '');
    }
    _scheduleSessionExpiry();
    notifyListeners();
  }

  Future<void> _clearSessionStorage() async {
    await DatabaseHelper.instance.setSetting('session_token', '');
    await DatabaseHelper.instance.setSetting('remember_user_id', '');
  }

  void _scheduleSessionExpiry() {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    final expires = _expiresAt;
    if (expires == null) return;
    final remaining = expires.difference(DateTime.now());
    if (remaining <= Duration.zero) {
      _expireSession();
      return;
    }
    _sessionTimer = Timer(remaining, _expireSession);
  }

  Future<void> _expireSession() async {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _user = null;
    _token = null;
    _expiresAt = null;
    _sessionNotice =
        'Tu sesión expiró por seguridad. Inicia sesión de nuevo.';
    await _clearSessionStorage();
    notifyListeners();
  }

  Future<bool> validateSession() async {
    if (_token == null || _expiresAt == null) return false;
    if (_expiresAt!.isBefore(DateTime.now())) {
      await _expireSession();
      return false;
    }
    final session = await AuthService.restoreSession(_token!);
    if (session == null) {
      await _expireSession();
      return false;
    }
    _user = session.user;
    _expiresAt = session.expiresAt;
    _scheduleSessionExpiry();
    notifyListeners();
    return true;
  }

  String? consumeSessionNotice() {
    final notice = _sessionNotice;
    _sessionNotice = null;
    return notice;
  }

  Future<void> logout() async {
    _sessionTimer?.cancel();
    _sessionTimer = null;
    _user = null;
    _token = null;
    _expiresAt = null;
    _sessionNotice = null;
    await _clearSessionStorage();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await DatabaseHelper.instance.setSetting('theme_mode', _themeValue(mode));
    notifyListeners();
  }

  Future<void> setIotConfig(String ip, String path) async {
    _iotIp = ip.trim();
    _iotPath = path.trim().isEmpty ? '/data' : path.trim();
    await DatabaseHelper.instance.setSetting('iot_ip', _iotIp);
    await DatabaseHelper.instance.setSetting('iot_path', _iotPath);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String nombre,
    String? telefono,
  }) async {
    if (_user == null) return;
    await AuthService.updateProfile(
      _user!.id,
      nombre: nombre,
      telefono: telefono,
    );
    _user = await AuthService.byId(_user!.id);
    notifyListeners();
  }
}
