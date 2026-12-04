import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/data/records_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../modules/screens/record_form_screen.dart';

class FitosanidadScreen extends StatefulWidget {
  const FitosanidadScreen({super.key});

  @override
  State<FitosanidadScreen> createState() => _FitosanidadScreenState();
}

class _FitosanidadScreenState extends State<FitosanidadScreen> {
  String _submoduleKey = 'enfermedades';
  late Future<List<RecordItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<RecordItem>> _load() =>
      RecordsRepository.list('fitosanidad', _submoduleKey);

  void _reload() {
    setState(() => _future = _load());
  }

  void _select(String key) {
    if (_submoduleKey == key) return;
    setState(() {
      _submoduleKey = key;
      _future = _load();
    });
  }

  Future<void> _openForm([RecordItem? item]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          moduleKey: 'fitosanidad',
          submoduleKey: _submoduleKey,
          existing: item,
        ),
      ),
    );
    if (changed == true) _reload();
  }

  Future<void> _delete(RecordItem item) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Eliminar registro',
      message: '¿Eliminar "${item.title}" permanentemente?',
    );
    if (!ok) return;
    await RecordsRepository.delete(item);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final spec = ModuleCatalog.submodule('fitosanidad', _submoduleKey)!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Fitosanidad')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: Text(_submoduleKey == 'enfermedades' ? 'Enfermedad' : 'Tratamiento'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: FutureBuilder<List<RecordItem>>(
            future: _future,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <RecordItem>[];
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.coral.withValues(alpha: dark ? 0.26 : 0.18),
                        const Color(0xFFF59E0B).withValues(alpha: 0.08),
                      ],
                    ),
                    borderColor: AppTheme.coral.withValues(alpha: 0.28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: AppTheme.coral.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.healing_rounded,
                            color: AppTheme.coral,
                            size: 26,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Sanidad vegetal',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Documenta enfermedades con fotografía y define un tratamiento claro para cada cultivo.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      children: [
                        _Tab(
                          label: 'Enfermedades',
                          icon: Icons.coronavirus_outlined,
                          selected: _submoduleKey == 'enfermedades',
                          onTap: () => _select('enfermedades'),
                        ),
                        const SizedBox(width: 6),
                        _Tab(
                          label: 'Tratamientos',
                          icon: Icons.medication_outlined,
                          selected: _submoduleKey == 'tratamiento',
                          onTap: () => _select('tratamiento'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          spec.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${items.length} registros',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (items.isEmpty)
                    EmptyState(
                      icon: spec.icon,
                      title: 'Sin ${spec.label.toLowerCase()}',
                      message: spec.description,
                      actionLabel: 'Crear registro',
                      onAction: () => _openForm(),
                    )
                  else
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _FitoCard(
                          item: item,
                          isTreatment: _submoduleKey == 'tratamiento',
                          onTap: () => _openForm(item),
                          onDelete: () => _delete(item),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppTheme.mint : AppTheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? accent.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent.withValues(alpha: 0.4) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? accent : Theme.of(context).textTheme.bodySmall?.color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accent : Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FitoCard extends StatelessWidget {
  final RecordItem item;
  final bool isTreatment;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _FitoCard({
    required this.item,
    required this.isTreatment,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final photo = item.photo;
    final hasPhoto = photo != null && photo.isNotEmpty && File(photo).existsSync();
    final severity = item.data['severidad']?.toString();
    final symptoms = item.data['sintomas']?.toString();
    final product = item.data['producto']?.toString();
    final dose = item.data['dosis']?.toString();
    final frequency = item.data['frecuencia']?.toString();
    final description = item.description;

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: hasPhoto
                ? Image.file(
                    File(photo),
                    width: 86,
                    height: 96,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 86,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.coral.withValues(alpha: 0.2),
                          const Color(0xFFF59E0B).withValues(alpha: 0.12),
                        ],
                      ),
                    ),
                    child: Icon(
                      isTreatment ? Icons.medication_outlined : Icons.coronavirus_outlined,
                      color: AppTheme.coral,
                      size: 30,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                    ),
                    PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      iconSize: 20,
                      onSelected: (value) {
                        if (value == 'edit') onTap();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Editar')),
                        PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                      ],
                    ),
                  ],
                ),
                if (severity != null && severity.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _severityColor(severity).withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Severidad $severity',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: _severityColor(severity),
                      ),
                    ),
                  ),
                if (isTreatment) ...[
                  if (product != null && product.isNotEmpty)
                    Text(
                      'Producto: $product',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  if (dose != null && dose.isNotEmpty)
                    Text(
                      'Dosis: $dose',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (frequency != null && frequency.isNotEmpty)
                    Text(
                      'Frecuencia: $frequency',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ] else if (symptoms != null && symptoms.isNotEmpty)
                  Text(
                    symptoms,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'crítica':
        return AppTheme.danger;
      case 'alta':
        return const Color(0xFFF97316);
      case 'media':
        return AppTheme.warning;
      default:
        return AppTheme.success;
    }
  }
}
