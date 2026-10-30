import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/parcela.dart';
import '../providers/cultivos_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import 'parcela_form_screen.dart';

class ParcelaDetailScreen extends StatelessWidget {
  final Parcela parcela;
  const ParcelaDetailScreen({super.key, required this.parcela});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(parcela.nombre),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => ParcelaFormScreen(parcela: parcela)),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Eliminar parcela'),
                    content: Text('¿Seguro que deseas eliminar "${parcela.nombre}"? Esta acción no se puede deshacer.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar', style: TextStyle(color: AppTheme.danger)),
                      ),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<CultivosProvider>().deleteParcela(parcela.id!);
                  if (context.mounted) Navigator.pop(context);
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'delete', child: Row(
                children: [
                  Icon(Icons.delete_outline, color: AppTheme.danger, size: 18),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: AppTheme.danger)),
                ],
              )),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Cabecera
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryGreen, AppTheme.lightGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.grass, color: Colors.white, size: 36),
                const SizedBox(height: 12),
                Text(parcela.nombre,
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                if (parcela.cultivo != null)
                  Text(parcela.cultivo!, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _Chip(label: parcela.estadoLabel),
                    const SizedBox(width: 8),
                    if (parcela.area != null)
                      _Chip(label: '${AppUtils.formatNumber(parcela.area!)} ${parcela.unidadArea}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Detalles
          _InfoCard(children: [
            if (parcela.variedad != null) _InfoRow(label: 'Variedad', value: parcela.variedad!),
            if (parcela.fechaSiembra != null)
              _InfoRow(label: 'Fecha de siembra', value: AppUtils.formatDate(parcela.fechaSiembra!)),
            if (parcela.fechaCosechaEstimada != null)
              _InfoRow(label: 'Cosecha estimada',
                  value: '${AppUtils.formatDate(parcela.fechaCosechaEstimada!)} · ${AppUtils.diasHasta(parcela.fechaCosechaEstimada!)}'),
            _InfoRow(label: 'Registrada', value: AppUtils.diasDesde(parcela.createdAt)),
          ]),
          if (parcela.notas != null) ...[
            const SizedBox(height: 16),
            _InfoCard(children: [
              const Text('Notas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textMedium)),
              const SizedBox(height: 8),
              Text(parcela.notas!, style: const TextStyle(fontSize: 14, height: 1.5)),
            ]),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.cardBorder),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMedium)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
