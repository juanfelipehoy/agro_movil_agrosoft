import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class FotoItem {
  final int? id;
  final String ruta;
  final String? titulo;
  final String? descripcion;
  final int? parcelaId;
  final String fecha;
  final String createdAt;

  const FotoItem({
    this.id,
    required this.ruta,
    this.titulo,
    this.descripcion,
    this.parcelaId,
    required this.fecha,
    required this.createdAt,
  });

  factory FotoItem.fromMap(Map<String, dynamic> m) => FotoItem(
        id: m['id'] as int?,
        ruta: m['ruta'] as String,
        titulo: m['titulo'] as String?,
        descripcion: m['descripcion'] as String?,
        parcelaId: m['parcela_id'] as int?,
        fecha: m['fecha'] as String,
        createdAt: m['created_at'] as String,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'ruta': ruta,
        'titulo': titulo,
        'descripcion': descripcion,
        'parcela_id': parcelaId,
        'fecha': fecha,
        'created_at': createdAt,
      };

  File get file => File(ruta);
  bool get exists => File(ruta).existsSync();
}

class GaleriaProvider extends ChangeNotifier {
  List<FotoItem> _fotos = [];
  bool _isLoading = false;

  List<FotoItem> get fotos => _fotos;
  bool get isLoading => _isLoading;

  GaleriaProvider() { load(); }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final maps = await DatabaseHelper.instance.query('fotos', orderBy: 'fecha DESC');
    _fotos = maps.map((m) => FotoItem.fromMap(m)).where((f) => f.exists).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addFoto(String ruta, {String? titulo, String? descripcion, int? parcelaId}) async {
    try {
      final now = AppUtils.nowIso();
      final map = FotoItem(
        ruta: ruta,
        titulo: titulo,
        descripcion: descripcion,
        parcelaId: parcelaId,
        fecha: now,
        createdAt: now,
      ).toMap();
      final id = await DatabaseHelper.instance.insert('fotos', map);
      _fotos.insert(0, FotoItem.fromMap({...map, 'id': id}));
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> delete(FotoItem foto) async {
    try {
      await DatabaseHelper.instance.delete('fotos', foto.id!);
      // Intentar eliminar el archivo físico
      try { foto.file.deleteSync(); } catch (_) {}
      _fotos.removeWhere((f) => f.id == foto.id);
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }
}
