import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../database/database_helper.dart';

class JwtToken {
  final String token;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String tokenId;

  const JwtToken({
    required this.token,
    required this.issuedAt,
    required this.expiresAt,
    required this.tokenId,
  });
}

class JwtPayload {
  final int userId;
  final String nombre;
  final String email;
  final String rol;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final String tokenId;

  const JwtPayload({
    required this.userId,
    required this.nombre,
    required this.email,
    required this.rol,
    required this.issuedAt,
    required this.expiresAt,
    required this.tokenId,
  });

  factory JwtPayload.fromMap(Map<String, dynamic> map) {
    final userId = int.tryParse('${map['sub'] ?? ''}');
    final issued = (map['iat'] as num?)?.toInt();
    final expires = (map['exp'] as num?)?.toInt();
    if (userId == null || issued == null || expires == null) {
      throw const FormatException('Token sin datos de sesión');
    }
    return JwtPayload(
      userId: userId,
      nombre: '${map['name'] ?? ''}',
      email: '${map['email'] ?? ''}',
      rol: '${map['role'] ?? 'Operador'}',
      issuedAt: DateTime.fromMillisecondsSinceEpoch(
        issued * 1000,
        isUtc: true,
      ),
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        expires * 1000,
        isUtc: true,
      ),
      tokenId: '${map['jti'] ?? ''}',
    );
  }
}

class JwtValidation {
  final JwtPayload? payload;
  final String? error;

  const JwtValidation.valid(this.payload) : error = null;
  const JwtValidation.invalid(this.error) : payload = null;

  bool get isValid => payload != null;
}

class JwtService {
  JwtService._();

  static const String _issuer = 'agro_movil';
  static const String _secretKey = 'jwt_secret';
  static final Random _random = Random.secure();

  static Future<String> _secret() async {
    final settings = await DatabaseHelper.instance.allSettings();
    final existing = settings[_secretKey];
    if (existing != null && existing.length >= 32) return existing;
    final bytes = List<int>.generate(48, (_) => _random.nextInt(256));
    final secret = base64UrlEncode(bytes);
    await DatabaseHelper.instance.setSetting(_secretKey, secret);
    return secret;
  }

  static String _encodePart(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static List<int> _decodePart(String part) =>
      base64Url.decode(base64Url.normalize(part));

  static List<int> _signature(String data, String secret) =>
      Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(data)).bytes;

  static bool _safeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }

  static String _randomId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  static Future<JwtToken> issue({
    required int userId,
    required String nombre,
    required String email,
    required String rol,
    required Duration ttl,
  }) async {
    final secret = await _secret();
    final now = DateTime.now().toUtc();
    final expires = now.add(ttl);
    final tokenId = _randomId();
    final header = _encodePart(
      utf8.encode(jsonEncode({'alg': 'HS256', 'typ': 'JWT'})),
    );
    final payload = _encodePart(
      utf8.encode(
        jsonEncode({
          'iss': _issuer,
          'sub': '$userId',
          'name': nombre,
          'email': email,
          'role': rol,
          'iat': now.millisecondsSinceEpoch ~/ 1000,
          'exp': expires.millisecondsSinceEpoch ~/ 1000,
          'jti': tokenId,
        }),
      ),
    );
    final signature = _encodePart(_signature('$header.$payload', secret));
    return JwtToken(
      token: '$header.$payload.$signature',
      issuedAt: now,
      expiresAt: expires,
      tokenId: tokenId,
    );
  }

  static Future<JwtValidation> verify(String token) async {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return const JwtValidation.invalid('Token incompleto');
      }
      final header = jsonDecode(utf8.decode(_decodePart(parts[0])));
      if (header is! Map ||
          header['alg'] != 'HS256' ||
          header['typ'] != 'JWT') {
        return const JwtValidation.invalid('Algoritmo de token no permitido');
      }
      final secret = await _secret();
      final expected = _signature('${parts[0]}.${parts[1]}', secret);
      final provided = _decodePart(parts[2]);
      if (!_safeEquals(expected, provided)) {
        return const JwtValidation.invalid('Firma del token inválida');
      }
      final decoded = jsonDecode(utf8.decode(_decodePart(parts[1])));
      if (decoded is! Map<String, dynamic>) {
        return const JwtValidation.invalid('Contenido del token inválido');
      }
      if (decoded['iss'] != _issuer) {
        return const JwtValidation.invalid('Emisor de token no válido');
      }
      final payload = JwtPayload.fromMap(decoded);
      if (payload.expiresAt.isBefore(DateTime.now().toUtc())) {
        return const JwtValidation.invalid('La sesión expiró');
      }
      return JwtValidation.valid(payload);
    } catch (_) {
      return const JwtValidation.invalid('No se pudo validar la sesión');
    }
  }
}
