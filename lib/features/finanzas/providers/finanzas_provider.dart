import 'package:flutter/foundation.dart';
import '../models/transaccion.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class FinanzasProvider extends ChangeNotifier {
  List<Transaccion> _transacciones = [];
  bool _isLoading = false;

  List<Transaccion> get transacciones => _transacciones;
  bool get isLoading => _isLoading;

  double get totalIngresos => _transacciones
      .where((t) => t.esIngreso)
      .fold(0.0, (s, t) => s + t.monto);

  double get totalGastos => _transacciones
      .where((t) => !t.esIngreso)
      .fold(0.0, (s, t) => s + t.monto);

  double get balance => totalIngresos - totalGastos;

  List<Transaccion> get ingresos => _transacciones.where((t) => t.esIngreso).toList();
  List<Transaccion> get gastos => _transacciones.where((t) => !t.esIngreso).toList();

  FinanzasProvider() {
    load();
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final maps = await DatabaseHelper.instance.query('transacciones', orderBy: 'fecha DESC');
    _transacciones = maps.map((m) => Transaccion.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> add(Transaccion t) async {
    try {
      final now = AppUtils.nowIso();
      final map = t.toMap()..['created_at'] = now;
      final id = await DatabaseHelper.instance.insert('transacciones', map);
      _transacciones.insert(0, Transaccion.fromMap({...map, 'id': id}));
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(int id) async {
    try {
      await DatabaseHelper.instance.delete('transacciones', id);
      _transacciones.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Gastos agrupados por categoría
  Map<String, double> get gastosPorCategoria {
    final map = <String, double>{};
    for (final t in gastos) {
      map[t.categoria] = (map[t.categoria] ?? 0) + t.monto;
    }
    return map;
  }
}
