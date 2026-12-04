import 'package:flutter/material.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/data/records_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../fitosanidad/screens/fitosanidad_screen.dart';
import '../../iot/screens/iot_screen.dart';
import 'records_screen.dart';

class ModuleDetailScreen extends StatefulWidget {
  final ModuleSpec module;

  const ModuleDetailScreen({super.key, required this.module});

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> {
  late Future<Map<String, int>> _countsFuture;

  @override
  void initState() {
    super.initState();
    _countsFuture = RecordsRepository.countsForModule(widget.module.key);
  }

  void _reload() {
    setState(() {
      _countsFuture = RecordsRepository.countsForModule(widget.module.key);
    });
  }

  Future<void> _openSubmodule(SubmoduleSpec sub) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecordsScreen(
          moduleKey: widget.module.key,
          submoduleKey: sub.key,
        ),
      ),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final dark = AppTheme.isDark(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(module.label)),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: FutureBuilder<Map<String, int>>(
            future: _countsFuture,
            builder: (context, snapshot) {
              final counts = snapshot.data ?? const <String, int>{};
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(20),
                    gradient: LinearGradient(
                      colors: [
                        module.color.withValues(alpha: dark ? 0.22 : 0.16),
                        module.color.withValues(alpha: 0.03),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderColor: module.color.withValues(alpha: 0.28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: module.color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(module.icon, color: module.color, size: 28),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          module.label,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          module.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${module.submodules.length} entidades principales',
                          style: TextStyle(
                            color: module.color,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (module.key == 'iot') ...[
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Abrir panel en tiempo real',
                      icon: Icons.sensors_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const IotScreen()),
                      ),
                    ),
                  ],
                  if (module.key == 'fitosanidad') ...[
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Explorar enfermedades y tratamientos',
                      icon: Icons.healing_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FitosanidadScreen(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  Text(
                    'Entidades principales',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  ...module.submodules.map(
                    (sub) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        onTap: () => _openSubmodule(sub),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: module.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(sub.icon, color: module.color, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sub.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    sub.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            if ((counts[sub.key] ?? 0) > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: module.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  '${counts[sub.key]}',
                                  style: TextStyle(
                                    color: module.color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Theme.of(context).textTheme.bodySmall?.color,
                            ),
                          ],
                        ),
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
