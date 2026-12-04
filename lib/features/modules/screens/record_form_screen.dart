import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/data/records_repository.dart';
import '../../../core/services/media_service.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/primary_button.dart';

class RecordFormScreen extends StatefulWidget {
  final String moduleKey;
  final String submoduleKey;
  final RecordItem? existing;

  const RecordFormScreen({
    super.key,
    required this.moduleKey,
    required this.submoduleKey,
    this.existing,
  });

  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String?> _selects = {};
  final Map<String, String?> _photos = {};
  final _descriptionCtrl = TextEditingController();
  bool _saving = false;
  bool _dirtyPhoto = false;

  SubmoduleSpec get _spec =>
      ModuleCatalog.submodule(widget.moduleKey, widget.submoduleKey)!;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _descriptionCtrl.text = existing?.description ?? '';
    for (final field in _spec.fields) {
      if (field.type == FieldType.photo) {
        _photos[field.key] = existing?.data[field.key] as String?;
        continue;
      }
      if (field.type == FieldType.select) {
        final value = existing?.data[field.key]?.toString();
        _selects[field.key] =
            value != null && value.isNotEmpty ? value : null;
        continue;
      }
      _controllers[field.key] = TextEditingController(
        text: existing?.data[field.key]?.toString() ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _descriptionCtrl.dispose();
    super.dispose();
  }

  String _valueFor(String key) {
    final field = _spec.fields.firstWhere((f) => f.key == key);
    if (field.type == FieldType.select) return _selects[key] ?? '';
    if (field.type == FieldType.photo) return _photos[key] ?? '';
    return _controllers[key]?.text.trim() ?? '';
  }

  Future<void> _pickDate(String key) async {
    final controller = _controllers[key];
    if (controller == null) return;
    DateTime initial = DateTime.now();
    final parsed = DateTime.tryParse(controller.text);
    if (parsed != null) initial = parsed;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Selecciona una fecha',
    );
    if (picked != null) {
      controller.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {});
    }
  }

  Future<void> _pickPhoto(String key, bool camera) async {
    try {
      final path = await MediaService.pickImage(fromCamera: camera);
      if (path == null) return;
      setState(() {
        _photos[key] = path;
        _dirtyPhoto = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo abrir la cámara/galería: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final data = <String, dynamic>{};
    for (final field in _spec.fields) {
      data[field.key] = _valueFor(field.key);
    }
    final titleValue = _valueFor(_spec.resolvedTitleKey).trim();
    final title = titleValue.isEmpty ? _spec.label : titleValue;
    String? photo;
    for (final field in _spec.fields) {
      if (field.type == FieldType.photo) {
        final value = _photos[field.key];
        if (value != null && value.isNotEmpty) {
          photo = value;
          break;
        }
      }
    }
    final oldPhotos = <String>[];
    if (widget.existing != null) {
      for (final field in _spec.fields) {
        if (field.type == FieldType.photo) {
          final old = widget.existing!.data[field.key] as String?;
          if (old != null && old.isNotEmpty) oldPhotos.add(old);
        }
      }
    }
    try {
      await RecordsRepository.save(
        id: widget.existing?.id,
        module: widget.moduleKey,
        submodule: widget.submoduleKey,
        title: title,
        description: _descriptionCtrl.text.trim(),
        data: data,
        photo: photo,
        createdBy: context.read<AppState>().user?.email,
      );
      if (_dirtyPhoto) {
        for (final old in oldPhotos) {
          if (old != photo) await MediaService.deleteImage(old);
        }
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
    }
  }

  Future<void> _delete() async {
    if (widget.existing == null) return;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Eliminar registro',
      message: '¿Eliminar "${widget.existing!.title}" permanentemente?',
    );
    if (!ok) return;
    await RecordsRepository.delete(widget.existing!);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(editing ? 'Editar ${_spec.label.toLowerCase()}' : 'Nuevo ${_spec.label.toLowerCase()}'),
        actions: [
          if (editing)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Eliminar',
            ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (AppTheme.isDark(context) ? AppTheme.mint : AppTheme.primary)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(_spec.icon, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _spec.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      for (var i = 0; i < _spec.fields.length; i++) ...[
                        _buildField(_spec.fields[i]),
                        if (i != _spec.fields.length - 1)
                          const SizedBox(height: 14),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _descriptionCtrl,
                        maxLines: 4,
                        textInputAction: TextInputAction.newline,
                        decoration: const InputDecoration(
                          labelText: 'Descripción / observaciones',
                          hintText: 'Agrega detalles útiles para recordar después…',
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: editing ? 'Guardar cambios' : 'Crear registro',
                  icon: editing ? Icons.check_rounded : Icons.add_rounded,
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
                if (editing) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _saving ? null : _delete,
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Eliminar este registro'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(FieldSpec field) {
    switch (field.type) {
      case FieldType.select:
        final current = _selects[field.key];
        final options = <String>[...field.options];
        if (current != null &&
            current.isNotEmpty &&
            !options.contains(current)) {
          options.insert(0, current);
        }
        return DropdownButtonFormField<String>(
          initialValue: current,
          isExpanded: true,
          decoration: InputDecoration(labelText: field.label),
          items: options
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (value) => setState(() => _selects[field.key] = value),
          validator: field.required
              ? (value) => value == null || value.isEmpty
                  ? 'Selecciona ${field.label.toLowerCase()}'
                  : null
              : null,
        );
      case FieldType.date:
        return TextFormField(
          controller: _controllers[field.key],
          readOnly: true,
          onTap: () => _pickDate(field.key),
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.hint,
            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
          ),
          validator: field.required
              ? (value) => value == null || value.trim().isEmpty
                  ? 'Selecciona una fecha'
                  : null
              : null,
        );
      case FieldType.photo:
        final path = _photos[field.key];
        final exists = path != null && path.isNotEmpty && File(path).existsSync();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(field.label, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            if (exists)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(path),
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      onPressed: () => setState(() {
                        _photos[field.key] = null;
                        _dirtyPhoto = true;
                      }),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ),
                ],
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 22),
                decoration: BoxDecoration(
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Theme.of(context).dividerTheme.color ?? Colors.grey),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 30,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Agrega una fotografía',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(field.key, true),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Cámara'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickPhoto(field.key, false),
                    icon: const Icon(Icons.image_outlined, size: 18),
                    label: const Text('Galería'),
                  ),
                ),
              ],
            ),
          ],
        );
      case FieldType.multiline:
        return TextFormField(
          controller: _controllers[field.key],
          maxLines: 4,
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.hint,
            alignLabelWithHint: true,
          ),
          validator: field.required
              ? (value) => value == null || value.trim().isEmpty
                  ? 'Escribe ${field.label.toLowerCase()}'
                  : null
              : null,
        );
      case FieldType.number:
        return TextFormField(
          controller: _controllers[field.key],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.hint,
          ),
          validator: field.required
              ? (value) => value == null || value.trim().isEmpty
                  ? 'Escribe ${field.label.toLowerCase()}'
                  : null
              : null,
        );
      case FieldType.email:
      case FieldType.phone:
      case FieldType.text:
        return TextFormField(
          controller: _controllers[field.key],
          keyboardType: field.type == FieldType.email
              ? TextInputType.emailAddress
              : field.type == FieldType.phone
                  ? TextInputType.phone
                  : TextInputType.text,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: field.label,
            hintText: field.hint,
          ),
          validator: field.required
              ? (value) => value == null || value.trim().isEmpty
                  ? 'Escribe ${field.label.toLowerCase()}'
                  : null
              : null,
        );
    }
  }
}
