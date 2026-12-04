import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/data/records_repository.dart';
import '../../../core/services/iot_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../fitosanidad/screens/fitosanidad_screen.dart';
import '../../manual/screens/manual_screen.dart';
import '../../modules/screens/module_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenModules;
  final VoidCallback onOpenIot;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.onOpenModules,
    required this.onOpenIot,
    required this.onOpenSettings,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final modules = await RecordsRepository.countsByModule();
    final alerts = await RecordsRepository.alertsCount();
    return _HomeData(modules: modules, alerts: alerts);
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  String get _today {
    try {
      final text = DateFormat("EEEE d 'de' MMMM", 'es').format(DateTime.now());
      return text[0].toUpperCase() + text.substring(1);
    } catch (_) {
      return DateFormat('dd/MM/yyyy').format(DateTime.now());
    }
  }

  void _openModule(ModuleSpec module) {
    if (module.key == 'iot') {
      widget.onOpenIot();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => module.key == 'fitosanidad'
            ? const FitosanidadScreen()
            : ModuleDetailScreen(module: module),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final iot = context.watch<IotService>();
    final user = appState.user;
    final name = (user?.nombre ?? 'Agricultor').split(' ').first;
    final dark = AppTheme.isDark(context);
    final featuredKeys = ['cultivos', 'actividades', 'inventario', 'produccion', 'iot', 'fitosanidad'];
    final featured = ModuleCatalog.modules
        .where((m) => featuredKeys.contains(m.key))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: FutureBuilder<_HomeData>(
            future: _future,
            builder: (context, snapshot) {
              final data = snapshot.data;
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_greeting, $name',
                                style: Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 3),
                              Text(_today, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.onOpenSettings,
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: dark
                                    ? [AppTheme.mint, AppTheme.lime]
                                    : [AppTheme.primary, AppTheme.lightGreen],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user?.inicial ?? 'A',
                              style: TextStyle(
                                color: dark ? AppTheme.darkBg : Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: dark
                            ? [const Color(0xFF123D2C), const Color(0xFF0D2A1E), const Color(0xFF1B5C42)]
                            : [AppTheme.primaryDeep, AppTheme.primary, AppTheme.lightGreen],
                      ),
                      borderColor: Colors.white.withValues(alpha: 0.14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Tu campo, en tiempo real',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              const AppLogo(size: 44),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            iot.isConnected
                                ? 'Datos actualizados ${_relative(iot.lastUpdate)}'
                                : 'Conecta tus sensores para ver el clima del campo.',
                            style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                          ),
                          const SizedBox(height: 16),
                          if (iot.isConnected)
                            Row(
                              children: [
                                _WeatherStat(
                                  icon: Icons.thermostat_rounded,
                                  value: iot.values['temperatura'] == null
                                      ? '--'
                                      : iot.values['temperatura']!.toStringAsFixed(1),
                                  unit: '°C',
                                ),
                                const SizedBox(width: 10),
                                _WeatherStat(
                                  icon: Icons.water_drop_outlined,
                                  value: iot.values['humedad_aire'] == null
                                      ? '--'
                                      : iot.values['humedad_aire']!.toStringAsFixed(0),
                                  unit: '% aire',
                                ),
                                const SizedBox(width: 10),
                                _WeatherStat(
                                  icon: Icons.grass_rounded,
                                  value: iot.values['humedad_suelo'] == null
                                      ? '--'
                                      : iot.values['humedad_suelo']!.toStringAsFixed(0),
                                  unit: '% suelo',
                                ),
                              ],
                            )
                          else
                            GestureDetector(
                              onTap: widget.onOpenIot,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.sensors_rounded, color: Colors.white, size: 20),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Abrir panel IoT',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.arrow_forward_rounded, color: Colors.white70, size: 18),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.eco_outlined,
                            label: 'Cultivos',
                            value: '${data?.modules['cultivos'] ?? 0}',
                            color: const Color(0xFF4ADE80),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.event_note_outlined,
                            label: 'Actividades',
                            value: '${data?.modules['actividades'] ?? 0}',
                            color: const Color(0xFFA3E635),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.warning_amber_outlined,
                            label: 'Alertas',
                            value: '${data?.alerts ?? 0}',
                            color: const Color(0xFFFBBF24),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text('Accesos rápidos', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.sensors_rounded,
                            label: 'IoT',
                            color: const Color(0xFF22D3EE),
                            onTap: widget.onOpenIot,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.healing_rounded,
                            label: 'Fitosanidad',
                            color: AppTheme.coral,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const FitosanidadScreen()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.tune_rounded,
                            label: 'Ajustes',
                            color: const Color(0xFFA78BFA),
                            onTap: widget.onOpenSettings,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: Text('Tus módulos', style: Theme.of(context).textTheme.titleMedium),
                        ),
                        TextButton(
                          onPressed: widget.onOpenModules,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: const Size(0, 30),
                          ),
                          child: const Text('Ver todos'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: featured.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 2.05,
                      ),
                      itemBuilder: (context, index) {
                        final module = featured[index];
                        return GlassCard(
                          onTap: () => _openModule(module),
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: module.color.withValues(alpha: 0.13),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(module.icon, color: module.color, size: 19),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  module.label,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 17,
                                color: Theme.of(context).textTheme.bodySmall?.color,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    GlassCard(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ManualScreen()),
                      ),
                      padding: const EdgeInsets.all(16),
                      gradient: LinearGradient(
                        colors: [
                          (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.16),
                          (dark ? AppTheme.lime : AppTheme.lightGreen).withValues(alpha: 0.06),
                        ],
                      ),
                      borderColor: (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.22),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              color: dark ? AppTheme.mint : AppTheme.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Manual de uso',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Aprende a usar cada módulo en minutos.',
                                  style: TextStyle(fontSize: 11.5, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: dark ? AppTheme.mint : AppTheme.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Tus datos se guardan de forma segura en este dispositivo.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _relative(DateTime? date) {
    if (date == null) return 'hace un momento';
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 10) return 'ahora';
    if (diff.inSeconds < 60) return 'hace ${diff.inSeconds} s';
    if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
    return 'hace ${diff.inHours} h';
  }
}

class _HomeData {
  final Map<String, int> modules;
  final int alerts;

  const _HomeData({required this.modules, required this.alerts});
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String unit;

  const _WeatherStat({
    required this.icon,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    unit,
                    style: const TextStyle(color: Colors.white54, fontSize: 9),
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1),
          ),
          const SizedBox(height: 3),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
