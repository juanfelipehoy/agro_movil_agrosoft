import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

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
  static const int _pbkdf2Iterations = 50000;
  static const int _pbkdf2KeyLength = 32;
  static const Set<String> _selfRegisterRoles = {'Operador', 'Técnico'};

  static List<int> _newSaltBytes() =>
      List<int>.generate(18, (_) => _random.nextInt(256));

  static String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt::$password')).toString();

  static List<int> _pbkdf2(
    String password,
    List<int> salt,
    int iterations,
    int keyLength,
  ) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final result = <int>[];
    var block = 1;
    final blockBytes = ByteData(4);
    while (result.length < keyLength) {
      blockBytes.setUint32(0, block, Endian.big);
      var u = hmac
          .convert([...salt, ...blockBytes.buffer.asUint8List(0, 4)])
          .bytes;
      final t = List<int>.of(u);
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      result.addAll(t);
      block++;
    }
    return result.sublist(0, keyLength);
  }

  static String _hashPassword(String password, List<int> saltBytes) {
    final derived = _pbkdf2(
      password,
      saltBytes,
      _pbkdf2Iterations,
      _pbkdf2KeyLength,
    );
    return 'pbkdf2\$$_pbkdf2Iterations\$'
        '${base64UrlEncode(saltBytes)}\$${base64UrlEncode(derived)}';
  }

  static bool _bytesEqual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }

  static bool _verifyPassword(
    String storedHash,
    String salt,
    String password,
  ) {
    if (storedHash.startsWith('pbkdf2\$')) {
      final parts = storedHash.split('\$');
      if (parts.length != 4) return false;
      final iterations = int.tryParse(parts[1]);
      if (iterations == null || iterations <= 0) return false;
      try {
        final saltBytes = base64Url.decode(base64Url.normalize(parts[2]));
        final expected = base64Url.decode(base64Url.normalize(parts[3]));
        final actual = _pbkdf2(password, saltBytes, iterations, expected.length);
        return _bytesEqual(actual, expected);
      } catch (_) {
        return false;
      }
    }
    final legacy = utf8.encode(_hash(salt, password));
    return _bytesEqual(legacy, utf8.encode(storedHash));
  }

  static Future<void> ensureSeedUser() async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT COUNT(*) AS total FROM users',
    );
    final total = (rows.first['total'] as num?)?.toInt() ?? 0;
    if (total > 0) return;
    if (!kDebugMode) return;
    final saltBytes = _newSaltBytes();
    final now = AppUtils.nowIso();
    await DatabaseHelper.instance.insert('users', {
      'nombre': 'Administrador',
      'email': AppConstants.demoEmail,
      'password_hash': _hashPassword(AppConstants.demoPassword, saltBytes),
      'salt': base64UrlEncode(saltBytes),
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
    if (!_verifyPassword(
      row['password_hash'] as String,
      row['salt'] as String,
      password,
    )) {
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
    final effectiveRol =
        _selfRegisterRoles.contains(rol) ? rol : 'Operador';
    final saltBytes = _newSaltBytes();
    final now = AppUtils.nowIso();
    final id = await DatabaseHelper.instance.insert('users', {
      'nombre': nombre.trim(),
      'email': normalized,
      'password_hash': _hashPassword(password, saltBytes),
      'salt': base64UrlEncode(saltBytes),
      'rol': effectiveRol,
      'telefono': '',
      'activo': 1,
      'created_at': now,
      'updated_at': now,
    });
    final user = AppUser(
      id: id,
      nombre: nombre.trim(),
      email: normalized,
      rol: effectiveRol,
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
