import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/iot_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../iot/screens/iot_screen.dart';
import '../../manual/screens/manual_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.user;
    final dark = AppTheme.isDark(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 110),
            children: [
              Text('Ajustes', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 4),
              Text(
                'Personaliza tu experiencia en AgroMóvil.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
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
                          fontSize: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.nombre ?? 'Invitado',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user?.email ?? 'Sin sesión',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              user?.rol ?? 'Operador',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: dark ? AppTheme.mint : AppTheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _editProfile(context, appState),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Apariencia', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              GlassCard(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: _ThemeOption(
                        icon: Icons.light_mode_outlined,
                        label: 'Claro',
                        selected: appState.themeMode == ThemeMode.light,
                        onTap: () => appState.setThemeMode(ThemeMode.light),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ThemeOption(
                        icon: Icons.dark_mode_outlined,
                        label: 'Oscuro',
                        selected: appState.themeMode == ThemeMode.dark,
                        onTap: () => appState.setThemeMode(ThemeMode.dark),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ThemeOption(
                        icon: Icons.brightness_auto_outlined,
                        label: 'Sistema',
                        selected: appState.themeMode == ThemeMode.system,
                        onTap: () => appState.setThemeMode(ThemeMode.system),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Conexión IoT', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.router_outlined, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gateway WiFi',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${appState.iotIp}${appState.iotPath}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => _configureIot(context, appState),
                          child: const Text('Editar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.sensors_rounded),
                      title: const Text('Abrir panel en tiempo real'),
                      subtitle: const Text('WiFi, Bluetooth y modo demostración'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const IotScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Herramientas', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: const Text('Manual de uso'),
                      subtitle: const Text('Guía rápida de todos los módulos'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ManualScreen()),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: const Text('Acerca de AgroMóvil'),
                      subtitle: Text('Versión ${AppConstants.appVersion}'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _about(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Cerrar sesión',
                icon: Icons.logout_rounded,
                outline: true,
                color: AppTheme.danger,
                onPressed: () => _logout(context, appState),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'AgroMóvil · Hecho para el campo',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editProfile(BuildContext context, AppState appState) async {
    final nameCtrl = TextEditingController(text: appState.user?.nombre ?? '');
    final phoneCtrl = TextEditingController(text: appState.user?.telefono ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Teléfono'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await appState.updateProfile(
        nombre: nameCtrl.text,
        telefono: phoneCtrl.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil actualizado')),
        );
      }
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
  }

  Future<void> _configureIot(BuildContext context, AppState appState) async {
    final ipCtrl = TextEditingController(text: appState.iotIp);
    final pathCtrl = TextEditingController(text: appState.iotPath);
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configurar gateway'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ipCtrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'IP o host',
                hintText: '192.168.4.1',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pathCtrl,
              decoration: const InputDecoration(
                labelText: 'Ruta de datos',
                hintText: '/data',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'El ESP32 debe publicar un JSON con temperatura, humedad, suelo, UV, gas e infrarrojo.',
              style: TextStyle(fontSize: 11.5, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (saved == true) {
      await appState.setIotConfig(ipCtrl.text, pathCtrl.text);
      if (context.mounted) {
        context.read<IotService>().configure(
              ip: ipCtrl.text,
              path: pathCtrl.text,
            );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración IoT guardada')),
        );
      }
    }
    ipCtrl.dispose();
    pathCtrl.dispose();
  }

  Future<void> _logout(BuildContext context, AppState appState) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Cerrar sesión',
      message: '¿Deseas salir de AgroMóvil? Tus datos seguirán guardados.',
      confirmLabel: 'Salir',
    );
    if (!ok) return;
    await appState.logout();
  }

  void _about(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 70, withGlow: true),
            const SizedBox(height: 14),
            const Text(
              'AgroMóvil',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Versión ${AppConstants.appVersion}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text(
              'Gestión agrícola integral, sensores IoT y trazabilidad para tu campo. Funciona sin internet y guarda todo en tu dispositivo.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppTheme.mint : AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent.withValues(alpha: 0.6) : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? accent : Theme.of(context).textTheme.bodySmall?.color, size: 20),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? accent : Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
