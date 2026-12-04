import 'dart:convert';
import 'dart:io';

import '../constants/app_constants.dart';
import '../database/database_helper.dart';
import '../services/media_service.dart';
import '../state/app_state.dart';
import '../utils/app_utils.dart';

class RecordItem {
  final int id;
  final String module;
  final String submodule;
  final String title;
  final String description;
  final Map<String, dynamic> data;
  final String? photo;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RecordItem({
    required this.id,
    required this.module,
    required this.submodule,
    required this.title,
    required this.description,
    required this.data,
    required this.photo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RecordItem.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic> data = {};
    try {
      final decoded = jsonDecode(map['data'] as String? ?? '{}');
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {}
    return RecordItem(
      id: map['id'] as int,
      module: map['module'] as String,
      submodule: map['submodule'] as String,
      title: (map['title'] as String?)?.trim().isNotEmpty == true
          ? map['title'] as String
          : 'Sin título',
      description: map['description'] as String? ?? '',
      data: data,
      photo: map['photo'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class RecordsRepository {
  RecordsRepository._();

  static const Set<String> _iotSensorSubmodules = {
    'sensor_lecturas',
    'sensor_alertas',
  };

  static bool isIotSensorSubmodule(String moduleKey, String submoduleKey) =>
      moduleKey == 'iot' && _iotSensorSubmodules.contains(submoduleKey);

  static void _ensureSession() {
    final state = AppState.instance;
    if (state != null && !state.isAuthenticated) {
      throw StateError('Tu sesión expiró. Inicia sesión de nuevo.');
    }
  }

  static Future<RecordItem> _resolvePhoto(RecordItem item) async {
    final photo = item.photo;
    if (photo == null || photo.isEmpty) return item;
    try {
      if (await File(photo).exists()) return item;
    } catch (_) {}
    return RecordItem(
      id: item.id,
      module: item.module,
      submodule: item.submodule,
      title: item.title,
      description: item.description,
      data: item.data,
      photo: null,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
    );
  }

  static Future<List<RecordItem>> list(
    String module,
    String submodule, {
    String query = '',
  }) async {
    _ensureSession();
    final trimmed = query.trim();
    final where = StringBuffer('module = ? AND submodule = ?');
    final args = <dynamic>[module, submodule];
    if (trimmed.isNotEmpty) {
      const escape = " ESCAPE '\\'";
      where.write(
        ' AND (title LIKE ?$escape OR description LIKE ?$escape'
        ' OR data LIKE ?$escape)',
      );
      final escaped = trimmed
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      final like = '%$escaped%';
      args.addAll([like, like, like]);
    }
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT * FROM records WHERE $where ORDER BY updated_at DESC',
      args,
    );
    return Future.wait(
      rows.map((row) async => _resolvePhoto(RecordItem.fromMap(row))),
    );
  }

  static Future<List<RecordItem>> listIotSubmodule(
    String submoduleKey, {
    String query = '',
  }) async {
    _ensureSession();
    final q = query.trim().toLowerCase();
    bool matches(RecordItem item) =>
        q.isEmpty ||
        '${item.title} ${item.description} ${jsonEncode(item.data)}'
            .toLowerCase()
            .contains(q);
    if (submoduleKey == 'sensor_lecturas') {
      final rows = await DatabaseHelper.instance.query(
        'sensor_lecturas',
        orderBy: 'created_at DESC',
        limit: 300,
      );
      return rows
          .map((row) {
            final created = DateTime.tryParse(
                  row['created_at'] as String? ?? '',
                ) ??
                DateTime.now();
            final sensor = row['sensor'] as String? ?? 'Sensor';
            final valor = row['valor'];
            final unidad = row['unidad'] as String? ?? '';
            final estado = row['estado'] as String? ?? '';
            return RecordItem(
              id: row['id'] as int,
              module: 'iot',
              submodule: 'sensor_lecturas',
              title: sensor,
              description:
                  '${valor ?? '—'}${unidad.isEmpty ? '' : ' $unidad'}'
                  '${estado.isEmpty ? '' : ' · $estado'}',
              data: {
                'sensor': sensor,
                'valor': valor,
                'unidad': row['unidad'],
                'estado': row['estado'],
                'fecha': row['created_at'],
              },
              photo: null,
              createdAt: created,
              updatedAt: created,
            );
          })
          .where(matches)
          .toList();
    }
    if (submoduleKey == 'sensor_alertas') {
      final rows = await DatabaseHelper.instance.query(
        'sensor_alertas',
        orderBy: 'created_at DESC',
        limit: 300,
      );
      return rows
          .map((row) {
            final created = DateTime.tryParse(
                  row['created_at'] as String? ?? '',
                ) ??
                DateTime.now();
            final sensor = row['sensor'] as String? ?? 'Sensor';
            final mensaje = row['mensaje'] as String? ?? '';
            final nivel = row['nivel'] as String? ?? '';
            final leida = (row['leida'] as num?)?.toInt() == 1;
            return RecordItem(
              id: row['id'] as int,
              module: 'iot',
              submodule: 'sensor_alertas',
              title: sensor,
              description: leida ? mensaje : '$mensaje · Nueva',
              data: {
                'sensor': sensor,
                'mensaje': mensaje,
                'nivel': nivel,
                'leida': leida,
                'fecha': row['created_at'],
              },
              photo: null,
              createdAt: created,
              updatedAt: created,
            );
          })
          .where(matches)
          .toList();
    }
    return const [];
  }

  static Future<int> save({
    int? id,
    required String module,
    required String submodule,
    required String title,
    required String description,
    required Map<String, dynamic> data,
    String? photo,
    String? createdBy,
  }) async {
    _ensureSession();
    final now = AppUtils.nowIso();
    final values = {
      'module': module,
      'submodule': submodule,
      'title': title,
      'description': description,
      'data': jsonEncode(data),
      'photo': photo,
      'updated_at': now,
    };
    if (id == null) {
      values['created_at'] = now;
      values['created_by'] = createdBy ?? '';
      return DatabaseHelper.instance.insert('records', values);
    }
    return DatabaseHelper.instance.update('records', values, id);
  }

  static Future<void> delete(RecordItem item) async {
    _ensureSession();
    await DatabaseHelper.instance.delete('records', item.id);
    final candidates = <String?>[item.photo];
    for (final value in item.data.values) {
      if (value is String) candidates.add(value);
    }
    for (final path in candidates) {
      if (path != null && path.contains(AppConstants.fotosDirectoryName)) {
        await MediaService.deleteImage(path);
      }
    }
  }

  static Future<Map<String, int>> countsForModule(String module) async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT submodule, COUNT(*) AS total FROM records WHERE module = ? GROUP BY submodule',
      [module],
    );
    final counts = {
      for (final row in rows)
        row['submodule'] as String: (row['total'] as num).toInt(),
    };
    if (module == 'iot') {
      for (final table in _iotSensorSubmodules) {
        final sensorRows = await DatabaseHelper.instance.rawQuery(
          'SELECT COUNT(*) AS total FROM $table',
        );
        counts[table] =
            (sensorRows.first['total'] as num?)?.toInt() ?? 0;
      }
    }
    return counts;
  }

  static Future<Map<String, int>> countsByModule() async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT module, COUNT(*) AS total FROM records GROUP BY module',
    );
    return {
      for (final row in rows)
        row['module'] as String: (row['total'] as num).toInt(),
    };
  }

  static Future<int> total() async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT COUNT(*) AS total FROM records',
    );
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  static Future<int> alertsCount() async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT COUNT(*) AS total FROM sensor_alertas WHERE leida = 0',
    );
    return (rows.first['total'] as num?)?.toInt() ?? 0;
  }

  static Future<List<RecordItem>> recent({int limit = 5}) async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT * FROM records ORDER BY updated_at DESC LIMIT ?',
      [limit],
    );
    return Future.wait(
      rows.map((row) async => _resolvePhoto(RecordItem.fromMap(row))),
    );
  }
}
