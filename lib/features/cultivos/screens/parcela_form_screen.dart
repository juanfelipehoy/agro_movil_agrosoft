import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cultivos_provider.dart';
import '../models/parcela.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class ParcelaFormScreen extends StatefulWidget {
  final Parcela? parcela;
  const ParcelaFormScreen({super.key, this.parcela});

  @override
  State<ParcelaFormScreen> createState() => _ParcelaFormScreenState();
}

class _ParcelaFormScreenState extends State<ParcelaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  final _variedadCtrl = TextEditingController();

  String _unidadArea = 'hectáreas';
  String? _cultivo;
  String _estado = 'activo';
  DateTime? _fechaSiembra;
  DateTime? _fechaCosecha;
  bool _saving = false;

  bool get isEdit => widget.parcela != null;

  @override
  void initState() {
    super.initState();
    if (isEdit) {
      final p = widget.parcela!;
      _nombreCtrl.text = p.nombre;
      _areaCtrl.text = p.area?.toString() ?? '';
      _notasCtrl.text = p.notas ?? '';
      _variedadCtrl.text = p.variedad ?? '';
      _unidadArea = p.unidadArea;
      _cultivo = p.cultivo;
      _estado = p.estado;
      if (p.fechaSiembra != null) _fechaSiembra = DateTime.tryParse(p.fechaSiembra!);
      if (p.fechaCosechaEstimada != null) _fechaCosecha = DateTime.tryParse(p.fechaCosechaEstimada!);
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _areaCtrl.dispose();
    _notasCtrl.dispose();
    _variedadCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isSiembra) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppTheme.primaryGreen),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => isSiembra ? _fechaSiembra = picked : _fechaCosecha = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final now = AppUtils.nowIso();
    final parcela = Parcela(
      id: widget.parcela?.id,
      nombre: _nombreCtrl.text.trim(),
      area: double.tryParse(_areaCtrl.text),
      unidadArea: _unidadArea,
      cultivo: _cultivo,
      variedad: _variedadCtrl.text.trim().isEmpty ? null : _variedadCtrl.text.trim(),
      fechaSiembra: _fechaSiembra?.toIso8601String(),
      fechaCosechaEstimada: _fechaCosecha?.toIso8601String(),
      estado: _estado,
      notas: _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
      createdAt: widget.parcela?.createdAt ?? now,
      updatedAt: now,
    );

    final provider = context.read<CultivosProvider>();
    final ok = isEdit ? await provider.updateParcela(parcela) : await provider.addParcela(parcela);

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit ? 'Parcela actualizada' : 'Parcela registrada'),
          backgroundColor: AppTheme.primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(isEdit ? 'Editar parcela' : 'Nueva parcela'),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            TextButton(onPressed: _save, child: const Text('Guardar')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionLabel('Información básica'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre de la parcela *', prefixIcon: Icon(Icons.grass_outlined)),
              validator: (v) => v == null || v.trim().isEmpty ? 'El nombre es requerido' : null,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _areaCtrl,
                    decoration: const InputDecoration(labelText: 'Área', prefixIcon: Icon(Icons.straighten_outlined)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _unidadArea,
                    decoration: const InputDecoration(labelText: 'Unidad'),
                    items: const [
                      DropdownMenuItem(value: 'hectáreas', child: Text('ha')),
                      DropdownMenuItem(value: 'metros²', child: Text('m²')),
                      DropdownMenuItem(value: 'fanegadas', child: Text('fan.')),
                      DropdownMenuItem(value: 'cuadras', child: Text('cua.')),
                    ],
                    onChanged: (v) => setState(() => _unidadArea = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _SectionLabel('Cultivo'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _cultivo,
              decoration: const InputDecoration(labelText: 'Tipo de cultivo', prefixIcon: Icon(Icons.eco_outlined)),
              items: Parcela.cultivosComunes
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _cultivo = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _variedadCtrl,
              decoration: const InputDecoration(labelText: 'Variedad (opcional)', prefixIcon: Icon(Icons.science_outlined)),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),
            _SectionLabel('Fechas'),
            const SizedBox(height: 12),
            _DatePickerField(
              label: 'Fecha de siembra',
              date: _fechaSiembra,
              icon: Icons.calendar_today_outlined,
              onTap: () => _pickDate(true),
            ),
            const SizedBox(height: 12),
            _DatePickerField(
              label: 'Cosecha estimada',
              date: _fechaCosecha,
              icon: Icons.event_available_outlined,
              onTap: () => _pickDate(false),
            ),
            const SizedBox(height: 20),
            _SectionLabel('Estado'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: Parcela.estados.map((e) {
                final isSelected = _estado == e;
                return ChoiceChip(
                  label: Text(_estadoLabel(e)),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryGreen,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textDark,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _estado = e),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _SectionLabel('Notas adicionales'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notasCtrl,
              decoration: const InputDecoration(
                labelText: 'Observaciones',
                alignLabelWithHint: true,
                prefixIcon: Padding(padding: EdgeInsets.only(bottom: 60), child: Icon(Icons.notes_outlined)),
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(isEdit ? 'Actualizar parcela' : 'Registrar parcela'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _estadoLabel(String e) {
    switch (e) {
      case 'activo': return 'Activo';
      case 'cosechado': return 'Cosechado';
      case 'en_barbecho': return 'En barbecho';
      case 'abandonado': return 'Abandonado';
      default: return e;
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.primaryGreen));
  }
}

class _DatePickerField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final IconData icon;
  final VoidCallback onTap;

  const _DatePickerField({
    required this.label,
    required this.date,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppTheme.background,
          border: Border.all(color: AppTheme.cardBorder),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.textMedium, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                date != null ? AppUtils.formatDate(date!.toIso8601String()) : label,
                style: TextStyle(
                  color: date != null ? AppTheme.textDark : AppTheme.textLight,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(Icons.edit_calendar, color: AppTheme.primaryGreen, size: 18),
          ],
        ),
      ),
    );
  }
}
