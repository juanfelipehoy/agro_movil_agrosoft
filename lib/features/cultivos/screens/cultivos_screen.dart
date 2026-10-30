import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cultivos_provider.dart';
import '../models/parcela.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import 'parcela_form_screen.dart';
import 'parcela_detail_screen.dart';

class CultivosScreen extends StatelessWidget {
  const CultivosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Mis Cultivos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ParcelaFormScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<CultivosProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          }
          if (provider.parcelas.isEmpty) {
            return _EmptyState(
              onAdd: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ParcelaFormScreen()),
              ),
            );
          }
          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.loadParcelas,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _ResumenBanner(parcelas: provider.parcelas),
                const SizedBox(height: 20),
                Text('Todas las parcelas (${provider.parcelas.length})',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                ...provider.parcelas.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ParcelaCard(parcela: p),
                    )),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'cultivos_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ParcelaFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ResumenBanner extends StatelessWidget {
  final List<Parcela> parcelas;
  const _ResumenBanner({required this.parcelas});

  @override
  Widget build(BuildContext context) {
    final activas = parcelas.where((p) => p.estado == 'activo').length;
    final totalArea = parcelas.fold<double>(0, (s, p) => s + (p.area ?? 0));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryGreen, AppTheme.lightGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'Parcelas activas',
              value: '$activas',
              icon: Icons.grass,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white30),
          Expanded(
            child: _StatItem(
              label: 'Área total',
              value: '${AppUtils.formatNumber(totalArea)} ha',
              icon: Icons.straighten,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white30),
          Expanded(
            child: _StatItem(
              label: 'Total parcelas',
              value: '${parcelas.length}',
              icon: Icons.layers,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatItem({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
            textAlign: TextAlign.center),
      ],
    );
  }
}

class _ParcelaCard extends StatelessWidget {
  final Parcela parcela;
  const _ParcelaCard({required this.parcela});

  Color get _estadoColor {
    switch (parcela.estado) {
      case 'activo': return AppTheme.success;
      case 'cosechado': return AppTheme.warning;
      case 'en_barbecho': return AppTheme.textLight;
      default: return AppTheme.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ParcelaDetailScreen(parcela: parcela)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.grass, color: AppTheme.primaryGreen, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(parcela.nombre, style: Theme.of(context).textTheme.titleMedium),
                  if (parcela.cultivo != null)
                    Text(parcela.cultivo!, style: Theme.of(context).textTheme.bodyMedium),
                  if (parcela.area != null)
                    Text('${AppUtils.formatNumber(parcela.area!)} ${parcela.unidadArea}',
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _estadoColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    parcela.estadoLabel,
                    style: TextStyle(fontSize: 11, color: _estadoColor, fontWeight: FontWeight.w600),
                  ),
                ),
                if (parcela.fechaSiembra != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Siembra: ${AppUtils.formatDate(parcela.fechaSiembra!)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppTheme.textLight, size: 18),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.grass, size: 48, color: AppTheme.primaryGreen),
            ),
            const SizedBox(height: 24),
            Text('Sin cultivos registrados',
                style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'Agrega tu primera parcela o cultivo para comenzar a llevar el control de tu campo.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Agregar parcela'),
            ),
          ],
        ),
      ),
    );
  }
}
