import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../iot/screens/iot_screen.dart';
import '../../modules/screens/modules_screen.dart';
import '../../settings/screens/settings_screen.dart';
import 'home_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final screens = [
      HomeScreen(
        onOpenModules: () => _goTo(1),
        onOpenIot: () => _goTo(2),
        onOpenSettings: () => _goTo(3),
      ),
      const ModulesScreen(),
      const IotScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: (dark ? AppTheme.darkSurface : Colors.white).withValues(alpha: 0.96),
          border: Border(
            top: BorderSide(
              color: dark ? Colors.white.withValues(alpha: 0.06) : AppTheme.lightBorder,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.3 : 0.06),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavButton(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Inicio',
                  active: _index == 0,
                  onTap: () => _goTo(0),
                ),
                _NavButton(
                  icon: Icons.grid_view_outlined,
                  activeIcon: Icons.grid_view_rounded,
                  label: 'Módulos',
                  active: _index == 1,
                  onTap: () => _goTo(1),
                ),
                _NavButton(
                  icon: Icons.sensors_outlined,
                  activeIcon: Icons.sensors_rounded,
                  label: 'IoT',
                  active: _index == 2,
                  onTap: () => _goTo(2),
                ),
                _NavButton(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Ajustes',
                  active: _index == 3,
                  onTap: () => _goTo(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final color = active
        ? (dark ? AppTheme.mint : AppTheme.primary)
        : (dark ? AppTheme.darkMuted : AppTheme.lightMuted);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
