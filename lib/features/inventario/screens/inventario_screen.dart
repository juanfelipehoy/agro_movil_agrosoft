import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inventario_provider.dart';
import '../models/item_inventario.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class InventarioScreen extends StatefulWidget {
  const InventarioScreen({super.key});

  @override
  State<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends State<InventarioScreen> {
  String? _categoriaFiltro;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Inventario')),
      body: Consumer<InventarioProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          }
          if (provider.items.isEmpty) {
            return _EmptyInventario(onAdd: () => _showForm(context));
          }

          final categorias = provider.porCategoria.keys.toList();
          final itemsFiltrados = _categoriaFiltro == null
              ? provider.items
              : provider.items.where((i) => i.categoria == _categoriaFiltro).toList();

          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Alertas de stock bajo
                if (provider.itemsStockBajo.isNotEmpty)
                  _AlertaBanner(count: provider.itemsStockBajo.length),
                const SizedBox(height: 12),
                // Filtros de categoría
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FiltroChip(
                        label: 'Todos',
                        selected: _categoriaFiltro == null,
                        onTap: () => setState(() => _categoriaFiltro = null),
                      ),
                      ...categorias.map((c) => _FiltroChip(
                        label: c,
                        selected: _categoriaFiltro == c,
                        onTap: () => setState(() => _categoriaFiltro = c),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text('${itemsFiltrados.length} item(s)', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                ...itemsFiltrados.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ItemTile(item: item),
                )),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'inventario_fab',
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context, [ItemInventario? item]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InventarioForm(item: item),
    );
  }
}

class _AlertaBanner extends StatelessWidget {
  final int count;
  const _AlertaBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.1),
        border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_outlined, color: AppTheme.warning, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$count item(s) con stock bajo. ¡Revisa tu inventario!',
              style: const TextStyle(fontSize: 13, color: AppTheme.warning, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FiltroChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryGreen : AppTheme.surface,
          border: Border.all(color: selected ? AppTheme.primaryGreen : AppTheme.cardBorder),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppTheme.textMedium,
          ),
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final ItemInventario item;
  const _ItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(
          color: item.stockBajo ? AppTheme.warning.withOpacity(0.5) : AppTheme.cardBorder,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              item.stockBajo ? Icons.warning_amber : Icons.inventory_2_outlined,
              color: item.stockBajo ? AppTheme.warning : AppTheme.primaryGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nombre, style: Theme.of(context).textTheme.titleMedium),
                Text(item.categoria, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${AppUtils.formatNumber(item.cantidad)} ${item.unidad ?? ''}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: item.stockBajo ? AppTheme.warning : AppTheme.textDark,
                ),
              ),
              if (item.stockBajo)
                const Text('Stock bajo', style: TextStyle(fontSize: 10, color: AppTheme.warning)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InventarioForm extends StatefulWidget {
  final ItemInventario? item;
  const _InventarioForm({this.item});

  @override
  State<_InventarioForm> createState() => _InventarioFormState();
}

class _InventarioFormState extends State<_InventarioForm> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _cantCtrl = TextEditingController();
  final _unidadCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _stockMinCtrl = TextEditingController();
  String? _categoria;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.item != null) {
      final i = widget.item!;
      _nombreCtrl.text = i.nombre;
      _cantCtrl.text = i.cantidad.toString();
      _unidadCtrl.text = i.unidad ?? '';
      _precioCtrl.text = i.precioUnitario?.toString() ?? '';
      _stockMinCtrl.text = i.stockMinimo?.toString() ?? '';
      _categoria = i.categoria;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = AppUtils.nowIso();
    final item = ItemInventario(
      id: widget.item?.id,
      nombre: _nombreCtrl.text.trim(),
      categoria: _categoria!,
      cantidad: double.tryParse(_cantCtrl.text) ?? 0,
      unidad: _unidadCtrl.text.trim().isEmpty ? null : _unidadCtrl.text.trim(),
      precioUnitario: double.tryParse(_precioCtrl.text),
      stockMinimo: double.tryParse(_stockMinCtrl.text),
      createdAt: widget.item?.createdAt ?? now,
      updatedAt: now,
    );
    final provider = context.read<InventarioProvider>();
    final ok = widget.item != null ? await provider.update(item) : await provider.add(item);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24)),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.item == null ? 'Nuevo ítem' : 'Editar ítem',
                      style: Theme.of(context).textTheme.headlineMedium),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nombreCtrl,
                decoration: const InputDecoration(labelText: 'Nombre *', prefixIcon: Icon(Icons.inventory_outlined)),
                validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _categoria,
                decoration: const InputDecoration(labelText: 'Categoría *', prefixIcon: Icon(Icons.category_outlined)),
                items: ItemInventario.categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _categoria = v),
                validator: (v) => v == null ? 'Selecciona categoría' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    controller: _cantCtrl,
                    decoration: const InputDecoration(labelText: 'Cantidad *'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: _unidadCtrl,
                    decoration: const InputDecoration(labelText: 'Unidad (kg, L, u...)'),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    controller: _precioCtrl,
                    decoration: const InputDecoration(labelText: 'Precio/unidad', prefixIcon: Icon(Icons.attach_money)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: TextFormField(
                    controller: _stockMinCtrl,
                    decoration: const InputDecoration(labelText: 'Stock mínimo', prefixIcon: Icon(Icons.warning_amber_outlined)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  )),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Guardando...' : (widget.item == null ? 'Agregar al inventario' : 'Actualizar')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyInventario extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyInventario({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined, size: 64, color: AppTheme.textLight),
            const SizedBox(height: 16),
            Text('Sin ítems en inventario', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text('Registra semillas, fertilizantes, herramientas y más.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Agregar ítem')),
          ],
        ),
      ),
    );
  }
}
