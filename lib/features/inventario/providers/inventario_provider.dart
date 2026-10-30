import 'package:flutter/foundation.dart';
import '../models/item_inventario.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/utils/app_utils.dart';

class InventarioProvider extends ChangeNotifier {
  List<ItemInventario> _items = [];
  bool _isLoading = false;

  List<ItemInventario> get items => _items;
  bool get isLoading => _isLoading;
  List<ItemInventario> get itemsStockBajo => _items.where((i) => i.stockBajo).toList();

  InventarioProvider() { load(); }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    final maps = await DatabaseHelper.instance.query('inventario', orderBy: 'nombre ASC');
    _items = maps.map((m) => ItemInventario.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> add(ItemInventario item) async {
    try {
      final now = AppUtils.nowIso();
      final map = item.toMap()
        ..['created_at'] = now
        ..['updated_at'] = now;
      final id = await DatabaseHelper.instance.insert('inventario', map);
      _items.add(ItemInventario.fromMap({...map, 'id': id}));
      _items.sort((a, b) => a.nombre.compareTo(b.nombre));
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> update(ItemInventario item) async {
    try {
      final now = AppUtils.nowIso();
      final updated = item.copyWith(updatedAt: now);
      await DatabaseHelper.instance.update('inventario', updated.toMap(), item.id!);
      final idx = _items.indexWhere((i) => i.id == item.id);
      if (idx != -1) _items[idx] = updated;
      notifyListeners();
      return true;
    } catch (_) { return false; }
  }

  Future<bool> delete(int id) async {
    await DatabaseHelper.instance.delete('inventario', id);
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
    return true;
  }

  Map<String, List<ItemInventario>> get porCategoria {
    final map = <String, List<ItemInventario>>{};
    for (final item in _items) {
      map.putIfAbsent(item.categoria, () => []).add(item);
    }
    return map;
  }
}
