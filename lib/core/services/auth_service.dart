import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../constants/app_constants.dart';
import '../database/database_helper.dart';
import '../utils/app_utils.dart';
import 'jwt_service.dart';

class AppUser {
  final int id;
  final String nombre;
  final String email;
  final String rol;
  final String? telefono;

  const AppUser({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    this.telefono,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] as int,
        nombre: map['nombre'] as String,
        email: map['email'] as String,
        rol: map['rol'] as String? ?? 'Operador',
        telefono: map['telefono'] as String?,
      );

  String get inicial => nombre.trim().isEmpty
      ? 'A'
      : nombre.trim().substring(0, 1).toUpperCase();
}

class AuthResult {
  final AppUser? user;
  final String? token;
  final DateTime? expiresAt;
  final String? error;

  const AuthResult({
    this.user,
    this.token,
    this.expiresAt,
    this.error,
  });

  bool get ok => user != null && token != null;
}

class AuthSession {
  final AppUser user;
  final String token;
  final DateTime expiresAt;

  const AuthSession({
    required this.user,
    required this.token,
    required this.expiresAt,
  });
}

class AuthService {
  AuthService._();

  static final _random = Random.secure();

  static String _newSalt() {
    final bytes = List<int>.generate(18, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt::$password')).toString();

  static Future<void> ensureSeedUser() async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT COUNT(*) AS total FROM users',
    );
    final total = (rows.first['total'] as num?)?.toInt() ?? 0;
    if (total > 0) return;
    final salt = _newSalt();
    final now = AppUtils.nowIso();
    await DatabaseHelper.instance.insert('users', {
      'nombre': 'Administrador',
      'email': AppConstants.demoEmail,
      'password_hash': _hash(salt, AppConstants.demoPassword),
      'salt': salt,
      'rol': 'Administrador',
      'telefono': '',
      'activo': 1,
      'created_at': now,
      'updated_at': now,
    });
  }

  static Duration _sessionTtl(bool remember) =>
      remember ? const Duration(days: 7) : const Duration(hours: 12);

  static Future<AuthResult> login(
    String email,
    String password, {
    bool remember = true,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || password.isEmpty) {
      return const AuthResult(error: 'Ingresa tu correo y contraseña.');
    }
    final rows = await DatabaseHelper.instance.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isEmpty) {
      return const AuthResult(error: 'No encontramos una cuenta con ese correo.');
    }
    final row = rows.first;
    if ((row['activo'] as num?)?.toInt() == 0) {
      return const AuthResult(error: 'Esta cuenta está desactivada.');
    }
    final hash = _hash(row['salt'] as String, password);
    if (hash != row['password_hash']) {
      return const AuthResult(error: 'La contraseña no es correcta.');
    }
    final user = AppUser.fromMap(row);
    final jwt = await JwtService.issue(
      userId: user.id,
      nombre: user.nombre,
      email: user.email,
      rol: user.rol,
      ttl: _sessionTtl(remember),
    );
    return AuthResult(
      user: user,
      token: jwt.token,
      expiresAt: jwt.expiresAt,
    );
  }

  static Future<AuthResult> register({
    required String nombre,
    required String email,
    required String password,
    String rol = 'Operador',
    bool remember = true,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (nombre.trim().length < 3) {
      return const AuthResult(error: 'Escribe tu nombre completo.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalized)) {
      return const AuthResult(error: 'El correo no es válido.');
    }
    if (password.length < 6) {
      return const AuthResult(error: 'La contraseña debe tener al menos 6 caracteres.');
    }
    final exists = await DatabaseHelper.instance.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (exists.isNotEmpty) {
      return const AuthResult(error: 'Ese correo ya está registrado.');
    }
    final salt = _newSalt();
    final now = AppUtils.nowIso();
    final id = await DatabaseHelper.instance.insert('users', {
      'nombre': nombre.trim(),
      'email': normalized,
      'password_hash': _hash(salt, password),
      'salt': salt,
      'rol': rol,
      'telefono': '',
      'activo': 1,
      'created_at': now,
      'updated_at': now,
    });
    final user = AppUser(
      id: id,
      nombre: nombre.trim(),
      email: normalized,
      rol: rol,
    );
    final jwt = await JwtService.issue(
      userId: user.id,
      nombre: user.nombre,
      email: user.email,
      rol: user.rol,
      ttl: _sessionTtl(remember),
    );
    return AuthResult(
      user: user,
      token: jwt.token,
      expiresAt: jwt.expiresAt,
    );
  }

  static Future<AuthSession?> restoreSession(String token) async {
    final validation = await JwtService.verify(token);
    if (!validation.isValid) return null;
    final payload = validation.payload!;
    final rows = await DatabaseHelper.instance.query(
      'users',
      where: 'id = ? AND activo = 1',
      whereArgs: [payload.userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final user = AppUser.fromMap(rows.first);
    if (user.email.toLowerCase() != payload.email.toLowerCase()) return null;
    return AuthSession(
      user: user,
      token: token,
      expiresAt: payload.expiresAt,
    );
  }

  static Future<AppUser?> byId(int id) async {
    final rows = await DatabaseHelper.instance.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  static Future<void> updateProfile(
    int id, {
    required String nombre,
    String? telefono,
  }) async {
    await DatabaseHelper.instance.update('users', {
      'nombre': nombre.trim(),
      'telefono': telefono?.trim() ?? '',
      'updated_at': AppUtils.nowIso(),
    }, id);
  }
}
