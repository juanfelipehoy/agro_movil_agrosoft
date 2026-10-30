import 'package:flutter/foundation.dart';
import '../models/parcela.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class CultivosProvider extends ChangeNotifier {
  List<Parcela> _parcelas = [];
  bool _isLoading = false;
  String? _error;

  List<Parcela> get parcelas => _parcelas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Parcela> get parcelasActivas =>
      _parcelas.where((p) => p.estado == 'activo').toList();

  CultivosProvider() {
    loadParcelas();
  }

  Future<void> loadParcelas() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final maps = await DatabaseHelper.instance.query(
        'parcelas',
        orderBy: 'updated_at DESC',
      );
      _parcelas = maps.map((m) => Parcela.fromMap(m)).toList();
    } catch (e) {
      _error = 'Error al cargar parcelas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addParcela(Parcela parcela) async {
    try {
      final now = AppUtils.nowIso();
      final map = parcela.copyWith(updatedAt: now).toMap()
        ..['created_at'] = now
        ..['updated_at'] = now;
      final id = await DatabaseHelper.instance.insert('parcelas', map);
      _parcelas.insert(0, Parcela.fromMap({...map, 'id': id}));
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateParcela(Parcela parcela) async {
    try {
      final now = AppUtils.nowIso();
      final updated = parcela.copyWith(updatedAt: now);
      await DatabaseHelper.instance.update('parcelas', updated.toMap(), parcela.id!);
      final idx = _parcelas.indexWhere((p) => p.id == parcela.id);
      if (idx != -1) _parcelas[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteParcela(int id) async {
    try {
      await DatabaseHelper.instance.delete('parcelas', id);
      _parcelas.removeWhere((p) => p.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
