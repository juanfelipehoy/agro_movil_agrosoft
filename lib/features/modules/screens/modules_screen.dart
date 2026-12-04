import 'package:flutter/material.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../fitosanidad/screens/fitosanidad_screen.dart';
import 'module_detail_screen.dart';

class ModulesScreen extends StatefulWidget {
  const ModulesScreen({super.key});

  @override
  State<ModulesScreen> createState() => _ModulesScreenState();
}

class _ModulesScreenState extends State<ModulesScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ModuleSpec> get _filtered {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return ModuleCatalog.modules;
    return ModuleCatalog.modules.where((m) {
      return m.label.toLowerCase().contains(query) ||
          m.description.toLowerCase().contains(query) ||
          m.submodules.any(
            (s) =>
                s.label.toLowerCase().contains(query) ||
                s.description.toLowerCase().contains(query),
          );
    }).toList();
  }

  void _open(ModuleSpec module) {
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
    final modules = _filtered;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
            children: [
              Text('Módulos', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 4),
              Text(
                'Todo tu agro, en un solo lugar.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar módulo o entidad…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              if (modules.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 60),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 44,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No encontramos ese módulo',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: modules.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.98,
                  ),
                  itemBuilder: (context, index) {
                    final module = modules[index];
                    return _ModuleCard(
                      module: module,
                      onTap: () => _open(module),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final ModuleSpec module;
  final VoidCallback onTap;

  const _ModuleCard({required this.module, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: module.color.withValues(alpha: dark ? 0.18 : 0.14),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: module.color.withValues(alpha: 0.24)),
            ),
            child: Icon(module.icon, color: module.color, size: 24),
          ),
          const Spacer(),
          Text(
            module.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
          const SizedBox(height: 5),
          Text(
            module.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${module.submodules.length} entidades',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: module.color,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: module.color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
