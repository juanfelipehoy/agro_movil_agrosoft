import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finanzas_provider.dart';
import '../models/transaccion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class FinanzasScreen extends StatelessWidget {
  const FinanzasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Finanzas')),
      body: Consumer<FinanzasProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          }
          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _BalanceCard(provider: provider),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _SummaryCard(
                      label: 'Ingresos',
                      amount: provider.totalIngresos,
                      color: AppTheme.success,
                      icon: Icons.arrow_upward,
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _SummaryCard(
                      label: 'Gastos',
                      amount: provider.totalGastos,
                      color: AppTheme.danger,
                      icon: Icons.arrow_downward,
                    )),
                  ],
                ),
                const SizedBox(height: 20),
                if (provider.transacciones.isEmpty)
                  const _EmptyFinanzas()
                else ...[
                  Text('Movimientos recientes', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ...provider.transacciones.take(30).map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _TransaccionTile(transaccion: t, onDelete: () => provider.delete(t.id!)),
                  )),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'finanzas_fab',
        onPressed: () => _showTransaccionSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showTransaccionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _TransaccionForm(),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final FinanzasProvider provider;
  const _BalanceCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final isPositive = provider.balance >= 0;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isPositive ? AppTheme.primaryGreen : AppTheme.danger,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Balance total', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            AppUtils.formatCurrency(provider.balance),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            isPositive ? '📈 Situación positiva' : '📉 Gastos superan ingresos',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;
  const _SummaryCard({required this.label, required this.amount, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.cardBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMedium)),
                Text(AppUtils.formatCurrency(amount),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransaccionTile extends StatelessWidget {
  final Transaccion transaccion;
  final VoidCallback onDelete;
  const _TransaccionTile({required this.transaccion, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = transaccion.esIngreso ? AppTheme.success : AppTheme.danger;
    return Dismissible(
      key: Key('t_${transaccion.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppTheme.danger.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: AppTheme.danger),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.cardBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(
                transaccion.esIngreso ? Icons.arrow_upward : Icons.arrow_downward,
                color: color,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(transaccion.categoria, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 13)),
                  if (transaccion.descripcion != null)
                    Text(transaccion.descripcion!, style: Theme.of(context).textTheme.bodySmall),
                  Text(AppUtils.formatDate(transaccion.fecha), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Text(
              '${transaccion.esIngreso ? '+' : '-'}${AppUtils.formatCurrency(transaccion.monto)}',
              style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransaccionForm extends StatefulWidget {
  const _TransaccionForm();

  @override
  State<_TransaccionForm> createState() => _TransaccionFormState();
}

class _TransaccionFormState extends State<_TransaccionForm> {
  final _formKey = GlobalKey<FormState>();
  final _montoCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _tipo = 'gasto';
  String? _categoria;
  DateTime _fecha = DateTime.now();
  bool _saving = false;

  List<String> get _categorias =>
      _tipo == 'ingreso' ? Transaccion.categoriasIngreso : Transaccion.categoriasGasto;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Nuevo movimiento', style: Theme.of(context).textTheme.headlineMedium),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Tipo selector
            Container(
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _TipoBtn(label: 'Gasto', selected: _tipo == 'gasto', color: AppTheme.danger,
                      onTap: () => setState(() { _tipo = 'gasto'; _categoria = null; })),
                  _TipoBtn(label: 'Ingreso', selected: _tipo == 'ingreso', color: AppTheme.success,
                      onTap: () => setState(() { _tipo = 'ingreso'; _categoria = null; })),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _montoCtrl,
              decoration: const InputDecoration(labelText: 'Monto *', prefixIcon: Icon(Icons.attach_money)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Ingresa el monto';
                if (double.tryParse(v) == null) return 'Monto inválido';
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration: const InputDecoration(labelText: 'Categoría *', prefixIcon: Icon(Icons.category_outlined)),
              items: _categorias.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _categoria = v),
              validator: (v) => v == null ? 'Selecciona una categoría' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción (opcional)', prefixIcon: Icon(Icons.notes_outlined)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _tipo == 'ingreso' ? AppTheme.success : AppTheme.primaryGreen,
                ),
                child: Text(_saving ? 'Guardando...' : 'Registrar $_tipo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final t = Transaccion(
      tipo: _tipo,
      categoria: _categoria!,
      monto: double.parse(_montoCtrl.text),
      descripcion: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      fecha: _fecha.toIso8601String(),
      createdAt: AppUtils.nowIso(),
    );
    final ok = await context.read<FinanzasProvider>().add(t);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }
}

class _TipoBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _TipoBtn({required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.textMedium,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyFinanzas extends StatelessWidget {
  const _EmptyFinanzas();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(Icons.account_balance_wallet_outlined, size: 64, color: AppTheme.textLight),
          const SizedBox(height: 16),
          Text('Sin movimientos', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Presiona + para registrar un gasto o ingreso', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
