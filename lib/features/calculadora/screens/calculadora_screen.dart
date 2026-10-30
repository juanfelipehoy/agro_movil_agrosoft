import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Calculadora Agrícola'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primaryGreen,
          labelColor: AppTheme.primaryGreen,
          unselectedLabelColor: AppTheme.textLight,
          tabs: const [
            Tab(text: 'Semillas'),
            Tab(text: 'Fertilizante'),
            Tab(text: 'Rendimiento'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _CalcSemillas(),
          _CalcFertilizante(),
          _CalcRendimiento(),
        ],
      ),
    );
  }
}

// ── Calculadora de Semillas ──
class _CalcSemillas extends StatefulWidget {
  const _CalcSemillas();

  @override
  State<_CalcSemillas> createState() => _CalcSemillasState();
}

class _CalcSemillasState extends State<_CalcSemillas> {
  final _areaCtrl = TextEditingController();
  final _distSurcoCtrl = TextEditingController(text: '0.5');
  final _distPlantaCtrl = TextEditingController(text: '0.3');
  final _pesoSemillaCtrl = TextEditingController(text: '5');
  double? _resultado;

  void _calcular() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final distSurco = double.tryParse(_distSurcoCtrl.text) ?? 1;
    final distPlanta = double.tryParse(_distPlantaCtrl.text) ?? 1;
    final pesoSemilla = double.tryParse(_pesoSemillaCtrl.text) ?? 1;

    if (area <= 0 || distSurco <= 0 || distPlanta <= 0) return;

    final plantas = (area * 10000) / (distSurco * distPlanta);
    final semillas = plantas * (pesoSemilla / 1000); // en kg
    setState(() => _resultado = semillas);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _CalcCard(
          titulo: '🌱 Semillas necesarias',
          descripcion: 'Calcula cuántos kg de semilla necesitas para tu parcela.',
          children: [
            _CalcField(controller: _areaCtrl, label: 'Área (hectáreas)', hint: 'Ej: 1.5'),
            _CalcField(controller: _distSurcoCtrl, label: 'Distancia entre surcos (m)', hint: 'Ej: 0.5'),
            _CalcField(controller: _distPlantaCtrl, label: 'Distancia entre plantas (m)', hint: 'Ej: 0.3'),
            _CalcField(controller: _pesoSemillaCtrl, label: 'Peso por semilla (g)', hint: 'Ej: 5'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _calcular, child: const Text('Calcular')),
            if (_resultado != null) ...[
              const SizedBox(height: 20),
              _ResultadoCard(
                label: 'Semillas necesarias',
                value: '${_resultado!.toStringAsFixed(2)} kg',
                icon: Icons.grass,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Calculadora de Fertilizante ──
class _CalcFertilizante extends StatefulWidget {
  const _CalcFertilizante();

  @override
  State<_CalcFertilizante> createState() => _CalcFertilizanteState();
}

class _CalcFertilizanteState extends State<_CalcFertilizante> {
  final _areaCtrl = TextEditingController();
  final _dosisCtrl = TextEditingController(text: '100');
  double? _resultado;

  void _calcular() {
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final dosis = double.tryParse(_dosisCtrl.text) ?? 0;
    if (area <= 0 || dosis <= 0) return;
    setState(() => _resultado = area * dosis);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _CalcCard(
          titulo: '🧪 Fertilizante necesario',
          descripcion: 'Calcula la cantidad de fertilizante para tu área de cultivo.',
          children: [
            _CalcField(controller: _areaCtrl, label: 'Área (hectáreas)', hint: 'Ej: 2'),
            _CalcField(controller: _dosisCtrl, label: 'Dosis recomendada (kg/ha)', hint: 'Ej: 100'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _calcular, child: const Text('Calcular')),
            if (_resultado != null) ...[
              const SizedBox(height: 20),
              _ResultadoCard(
                label: 'Fertilizante total',
                value: '${_resultado!.toStringAsFixed(1)} kg',
                icon: Icons.science,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ── Calculadora de Rendimiento ──
class _CalcRendimiento extends StatefulWidget {
  const _CalcRendimiento();

  @override
  State<_CalcRendimiento> createState() => _CalcRendimientoState();
}

class _CalcRendimientoState extends State<_CalcRendimiento> {
  final _produccionCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  double? _rendimiento;
  double? _ganancia;

  void _calcular() {
    final prod = double.tryParse(_produccionCtrl.text) ?? 0;
    final area = double.tryParse(_areaCtrl.text) ?? 0;
    final precio = double.tryParse(_precioCtrl.text) ?? 0;
    if (prod <= 0 || area <= 0) return;
    setState(() {
      _rendimiento = prod / area;
      _ganancia = precio > 0 ? prod * precio : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _CalcCard(
          titulo: '📊 Rendimiento de cosecha',
          descripcion: 'Calcula el rendimiento por hectárea y la ganancia estimada.',
          children: [
            _CalcField(controller: _produccionCtrl, label: 'Producción total (kg)', hint: 'Ej: 5000'),
            _CalcField(controller: _areaCtrl, label: 'Área cosechada (ha)', hint: 'Ej: 2'),
            _CalcField(controller: _precioCtrl, label: 'Precio de venta por kg (\$) (opcional)', hint: 'Ej: 800'),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _calcular, child: const Text('Calcular')),
            if (_rendimiento != null) ...[
              const SizedBox(height: 20),
              _ResultadoCard(
                label: 'Rendimiento',
                value: '${_rendimiento!.toStringAsFixed(0)} kg/ha',
                icon: Icons.bar_chart,
              ),
              if (_ganancia != null) ...[
                const SizedBox(height: 12),
                _ResultadoCard(
                  label: 'Ganancia estimada',
                  value: '\$${_ganancia!.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}',
                  icon: Icons.attach_money,
                  color: AppTheme.success,
                ),
              ],
            ],
          ],
        ),
      ],
    );
  }
}

// ── Widgets compartidos de calculadora ──
class _CalcCard extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final List<Widget> children;
  const _CalcCard({required this.titulo, required this.descripcion, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.cardBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(descripcion, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }
}

class _CalcField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  const _CalcField({required this.controller, required this.label, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, hintText: hint),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    );
  }
}

class _ResultadoCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _ResultadoCard({required this.label, required this.value, required this.icon, this.color = AppTheme.primaryGreen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMedium)),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
