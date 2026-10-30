import 'package:flutter/material.dart';
import '../../features/cultivos/screens/cultivos_screen.dart';
import '../../features/finanzas/screens/finanzas_screen.dart';
import '../../features/actividades/screens/actividades_screen.dart';
import '../../features/inventario/screens/inventario_screen.dart';
import '../../features/notas/screens/notas_screen.dart';
import '../../features/galeria/screens/galeria_screen.dart';
import '../../features/calculadora/screens/calculadora_screen.dart';
import '../../features/manual/screens/manual_screen.dart';
import '../../core/theme/app_theme.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.grass_outlined, activeIcon: Icons.grass, label: 'Cultivos'),
    _NavItem(icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet, label: 'Finanzas'),
    _NavItem(icon: Icons.event_note_outlined, activeIcon: Icons.event_note, label: 'Actividades'),
    _NavItem(icon: Icons.inventory_2_outlined, activeIcon: Icons.inventory_2, label: 'Inventario'),
    _NavItem(icon: Icons.more_horiz, activeIcon: Icons.more_horiz, label: 'Más'),
  ];

  final List<Widget> _screens = const [
    CultivosScreen(),
    FinanzasScreen(),
    ActividadesScreen(),
    InventarioScreen(),
    _MasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.cardBorder, width: 1)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (i) {
                final item = _navItems[i];
                final isActive = _currentIndex == i;
                return _NavButton(
                  icon: isActive ? item.activeIcon : item.icon,
                  label: item.label,
                  isActive: isActive,
                  onTap: () => setState(() => _currentIndex = i),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primaryGreen.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? AppTheme.primaryGreen : AppTheme.textLight,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppTheme.primaryGreen : AppTheme.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ── Pantalla "Más" con accesos rápidos ──
class _MasScreen extends StatelessWidget {
  const _MasScreen();

  @override
  Widget build(BuildContext context) {
    final options = [
      _MasOption(icon: Icons.calculate_outlined, label: 'Calculadora', color: const Color(0xFF6366F1), screen: const CalculadoraScreen()),
      _MasOption(icon: Icons.sticky_note_2_outlined, label: 'Notas', color: const Color(0xFFF59E0B), screen: const NotasScreen()),
      _MasOption(icon: Icons.photo_library_outlined, label: 'Galería', color: const Color(0xFF3B82F6), screen: const GaleriaScreen()),
      _MasOption(icon: Icons.menu_book_outlined, label: 'Manual', color: AppTheme.primaryGreen, screen: const ManualScreen()),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Más opciones'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Herramientas', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: options.map((o) => _MasCard(option: o)).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _MasOption {
  final IconData icon;
  final String label;
  final Color color;
  final Widget screen;
  const _MasOption({required this.icon, required this.label, required this.color, required this.screen});
}

class _MasCard extends StatelessWidget {
  final _MasOption option;
  const _MasCard({super.key, required this.option});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => option.screen)),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: option.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(option.icon, color: option.color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(option.label, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
