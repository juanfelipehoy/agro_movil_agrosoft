import 'package:flutter/foundation.dart';
import '../models/actividad.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class ActividadesProvider extends ChangeNotifier {
  List<Actividad> _actividades = [];
  bool _isLoading = false;

  List<Actividad> get actividades => _actividades;
  bool get isLoading => _isLoading;

  List<Actividad> get pendientes => _actividades.where((a) => !a.completada).toList();
  List<Actividad> get completadas => _actividades.where((a) => a.completada).toList();

  ActividadesProvider() { load(); }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final maps = await DatabaseHelper.instance.query('actividades', orderBy: 'fecha DESC, created_at DESC');
    _actividades = maps.map((m) => Actividad.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> add(Actividad a) async {
    try {
      final map = a.toMap()..['created_at'] = AppUtils.nowIso();
      final id = await DatabaseHelper.instance.insert('actividades', map);
      _actividades.insert(0, Actividad.fromMap({...map, 'id': id}));
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<void> toggleCompletada(Actividad a) async {
    final updated = a.copyWith(completada: !a.completada);
    await DatabaseHelper.instance.update('actividades', updated.toMap(), a.id!);
    final idx = _actividades.indexWhere((x) => x.id == a.id);
    if (idx != -1) _actividades[idx] = updated;
    notifyListeners();
  }

  Future<bool> delete(int id) async {
    await DatabaseHelper.instance.delete('actividades', id);
    _actividades.removeWhere((a) => a.id == id);
    notifyListeners();
    return true;
  }
}
