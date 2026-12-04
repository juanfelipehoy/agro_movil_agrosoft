import 'dart:convert';

import '../database/database_helper.dart';
import '../services/media_service.dart';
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

  static Future<List<RecordItem>> list(
    String module,
    String submodule, {
    String query = '',
  }) async {
    final trimmed = query.trim();
    final where = StringBuffer('module = ? AND submodule = ?');
    final args = <dynamic>[module, submodule];
    if (trimmed.isNotEmpty) {
      where.write(' AND (title LIKE ? OR description LIKE ? OR data LIKE ?)');
      final like = '%$trimmed%';
      args.addAll([like, like, like]);
    }
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT * FROM records WHERE $where ORDER BY updated_at DESC',
      args,
    );
    return rows.map(RecordItem.fromMap).toList();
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
    await DatabaseHelper.instance.delete('records', item.id);
    await MediaService.deleteImage(item.photo);
  }

  static Future<Map<String, int>> countsForModule(String module) async {
    final rows = await DatabaseHelper.instance.rawQuery(
      'SELECT submodule, COUNT(*) AS total FROM records WHERE module = ? GROUP BY submodule',
      [module],
    );
    return {
      for (final row in rows)
        row['submodule'] as String: (row['total'] as num).toInt(),
    };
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
    return rows.map(RecordItem.fromMap).toList();
  }
}
