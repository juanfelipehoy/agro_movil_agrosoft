import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/actividades_provider.dart';
import '../models/actividad.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class ActividadesScreen extends StatelessWidget {
  const ActividadesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Diario de Campo')),
      body: Consumer<ActividadesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          }
          if (provider.actividades.isEmpty) {
            return _EmptyActividades(onAdd: () => _showForm(context));
          }
          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.load,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (provider.pendientes.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Pendientes (${provider.pendientes.length})',
                    color: AppTheme.warning,
                  ),
                  const SizedBox(height: 8),
                  ...provider.pendientes.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ActividadTile(actividad: a),
                  )),
                  const SizedBox(height: 16),
                ],
                if (provider.completadas.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Completadas (${provider.completadas.length})',
                    color: AppTheme.success,
                  ),
                  const SizedBox(height: 8),
                  ...provider.completadas.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ActividadTile(actividad: a),
                  )),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'actividades_fab',
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ActividadForm(),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color color;
  const _SectionHeader({required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _ActividadTile extends StatelessWidget {
  final Actividad actividad;
  const _ActividadTile({required this.actividad});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ActividadesProvider>();
    return Dismissible(
      key: Key('act_${actividad.id}'),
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
      onDismissed: (_) => provider.delete(actividad.id!),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: actividad.completada ? AppTheme.background : AppTheme.surface,
          border: Border.all(color: AppTheme.cardBorder),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => provider.toggleCompletada(actividad),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: actividad.completada ? AppTheme.success : Colors.transparent,
                  border: Border.all(
                    color: actividad.completada ? AppTheme.success : AppTheme.textLight,
                    width: 2,
                  ),
                ),
                child: actividad.completada
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    actividad.tipo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          decoration: actividad.completada ? TextDecoration.lineThrough : null,
                          color: actividad.completada ? AppTheme.textLight : null,
                        ),
                  ),
                  if (actividad.descripcion != null)
                    Text(actividad.descripcion!, style: Theme.of(context).textTheme.bodySmall),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 10, color: AppTheme.textLight),
                      const SizedBox(width: 3),
                      Text(AppUtils.formatDate(actividad.fecha), style: Theme.of(context).textTheme.bodySmall),
                      if (actividad.costo != null) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.attach_money, size: 10, color: AppTheme.textLight),
                        Text(AppUtils.formatCurrency(actividad.costo!), style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActividadForm extends StatefulWidget {
  const _ActividadForm();

  @override
  State<_ActividadForm> createState() => _ActividadFormState();
}

class _ActividadFormState extends State<_ActividadForm> {
  final _formKey = GlobalKey<FormState>();
  final _descCtrl = TextEditingController();
  final _costoCtrl = TextEditingController();
  final _productosCtrl = TextEditingController();
  String? _tipo;
  DateTime _fecha = DateTime.now();
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final a = Actividad(
      tipo: _tipo!,
      descripcion: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      fecha: _fecha.toIso8601String(),
      costo: double.tryParse(_costoCtrl.text),
      productosUsados: _productosCtrl.text.trim().isEmpty ? null : _productosCtrl.text.trim(),
      createdAt: AppUtils.nowIso(),
    );
    final ok = await context.read<ActividadesProvider>().add(a);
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Nueva actividad', style: Theme.of(context).textTheme.headlineMedium),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de actividad *', prefixIcon: Icon(Icons.agriculture_outlined)),
              items: Actividad.tiposActividad.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) => setState(() => _tipo = v),
              validator: (v) => v == null ? 'Selecciona un tipo' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción', prefixIcon: Icon(Icons.notes_outlined)),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costoCtrl,
              decoration: const InputDecoration(labelText: 'Costo (opcional)', prefixIcon: Icon(Icons.attach_money)),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _productosCtrl,
              decoration: const InputDecoration(labelText: 'Productos usados (opcional)', prefixIcon: Icon(Icons.science_outlined)),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: const Text('Registrar actividad'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyActividades extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyActividades({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_note_outlined, size: 64, color: AppTheme.textLight),
            const SizedBox(height: 16),
            Text('Sin actividades', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Registra riegos, fumigaciones, siembras y más.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Agregar actividad')),
          ],
        ),
      ),
    );
  }
}
