import 'package:flutter/foundation.dart';
import '../models/nota.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class NotasProvider extends ChangeNotifier {
  List<Nota> _notas = [];
  bool _isLoading = false;

  List<Nota> get notas => _notas;
  bool get isLoading => _isLoading;

  NotasProvider() { load(); }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final maps = await DatabaseHelper.instance.query('notas', orderBy: 'updated_at DESC');
    _notas = maps.map((m) => Nota.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> save(Nota nota) async {
    try {
      final now = AppUtils.nowIso();
      if (nota.id == null) {
        final map = nota.toMap()
          ..['created_at'] = now
          ..['updated_at'] = now;
        final id = await DatabaseHelper.instance.insert('notas', map);
        _notas.insert(0, Nota.fromMap({...map, 'id': id}));
      } else {
        final map = nota.toMap()..['updated_at'] = now;
        await DatabaseHelper.instance.update('notas', map, nota.id!);
        final idx = _notas.indexWhere((n) => n.id == nota.id);
        if (idx != -1) _notas[idx] = Nota.fromMap({...map, 'id': nota.id});
      }
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> delete(int id) async {
    await DatabaseHelper.instance.delete('notas', id);
    _notas.removeWhere((n) => n.id == id);
    notifyListeners();
    return true;
  }
}
