import 'package:flutter/material.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';

class ManualScreen extends StatefulWidget {
  const ManualScreen({super.key});

  @override
  State<ManualScreen> createState() => _ManualScreenState();
}

class _ManualScreenState extends State<ManualScreen> {
  bool _started = false;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Manual de uso')),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              GlassCard(
                padding: const EdgeInsets.all(22),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark
                      ? [const Color(0xFF123D2C), const Color(0xFF0D2A1E)]
                      : [AppTheme.primaryDeep, AppTheme.primary],
                ),
                borderColor: Colors.white.withValues(alpha: 0.12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppLogo(size: 58, withGlow: true),
                    const SizedBox(height: 16),
                    const Text(
                      'Manual AgroMóvil',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Una guía corta y clara para sacar el máximo a tu campo.',
                      style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                    ),
                    if (!_started) ...[
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Comenzar guía',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => setState(() => _started = true),
                      ),
                    ],
                  ],
                ),
              ),
              if (!_started) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _Highlight(
                        icon: Icons.wifi_off_rounded,
                        title: 'Sin internet',
                        subtitle: 'Funciona offline',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Highlight(
                        icon: Icons.lock_outline_rounded,
                        title: 'Seguro',
                        subtitle: 'Datos en tu móvil',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _Highlight(
                        icon: Icons.bolt_rounded,
                        title: 'Rápido',
                        subtitle: 'Todo en 2 toques',
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 18),
                Text(
                  'Lo esencial',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                const _ManualSection(
                  icon: Icons.touch_app_outlined,
                  title: 'Crear, editar y eliminar',
                  content:
                      'En cada entidad verás una lista. Usa el botón + para crear un registro, toca una tarjeta para editarla y abre el menú de tres puntos para eliminarla. Siempre te pediremos confirmación antes de borrar.',
                  initiallyExpanded: true,
                ),
                const SizedBox(height: 10),
                const _ManualSection(
                  icon: Icons.description_outlined,
                  title: 'Descripciones que ayudan',
                  content:
                      'Cada registro tiene una descripción y observaciones. Escribe detalles del clima, la parcela o el producto para mantener una trazabilidad clara y útil.',
                ),
                const SizedBox(height: 10),
                const _ManualSection(
                  icon: Icons.sensors_rounded,
                  title: 'Sensores en tiempo real',
                  content:
                      'Abre la pestaña IoT. Por WiFi, configura la IP del gateway en Ajustes y pulsa WiFi. Por Bluetooth, activa el Bluetooth, pulsa Bluetooth, busca tu dispositivo y conéctalo. Si no tienes hardware, usa el modo Demostración para ver los sensores en vivo.',
                ),
                const SizedBox(height: 22),
                Text(
                  'Módulos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ...ModuleCatalog.modules.map(
                  (module) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ManualSection(
                      icon: module.icon,
                      title: module.label,
                      content:
                          '${module.description}\n\nEntidades: ${module.submodules.map((s) => s.label).join(', ')}.\n\nAbre el módulo desde la pestaña Módulos, elige una entidad y crea tu primer registro con el botón +.',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _ManualSection(
                  icon: Icons.lightbulb_outline_rounded,
                  title: 'Consejos para empezar',
                  content:
                      '1. Registra tus lotes y cultivos.\n2. Anota actividades y evidencias con foto.\n3. Controla insumos y proveedores.\n4. Revisa las alertas IoT cada mañana.\n5. Documenta enfermedades con fotografía y tratamiento.',
                ),
                const SizedBox(height: 10),
                const _ManualSection(
                  icon: Icons.help_outline_rounded,
                  title: 'Preguntas frecuentes',
                  content:
                      '¿Necesito internet? Solo para el gateway WiFi. El resto funciona offline.\n\n¿Dónde se guardan mis datos? En este dispositivo, en una base de datos local.\n\n¿Puedo eliminar lo que creé? Sí, desde el menú de cada registro o dentro del formulario.\n\n¿Cómo cierro sesión? En Ajustes, botón Cerrar sesión.',
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'AgroMóvil · Tu campo, en tiempo real',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _Highlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, size: 20, color: dark ? AppTheme.mint : AppTheme.primary),
          const SizedBox(height: 7),
          Text(
            title,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ManualSection extends StatefulWidget {
  final IconData icon;
  final String title;
  final String content;
  final bool initiallyExpanded;

  const _ManualSection({
    required this.icon,
    required this.title,
    required this.content,
    this.initiallyExpanded = false,
  });

  @override
  State<_ManualSection> createState() => _ManualSectionState();
}

class _ManualSectionState extends State<_ManualSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppTheme.mint : AppTheme.primary;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, size: 19, color: accent),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(15, 0, 15, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(color: Theme.of(context).dividerTheme.color),
                  const SizedBox(height: 8),
                  Text(
                    widget.content,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}
