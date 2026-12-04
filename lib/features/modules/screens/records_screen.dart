import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/data/module_catalog.dart';
import '../../../core/data/records_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../shared/widgets/app_background.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/glass_card.dart';
import 'record_form_screen.dart';

class RecordsScreen extends StatefulWidget {
  final String moduleKey;
  final String submoduleKey;

  const RecordsScreen({
    super.key,
    required this.moduleKey,
    required this.submoduleKey,
  });

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final _searchCtrl = TextEditingController();
  List<RecordItem> _items = [];
  bool _loading = true;
  Timer? _debounce;

  SubmoduleSpec get _spec =>
      ModuleCatalog.submodule(widget.moduleKey, widget.submoduleKey)!;

  bool get _readOnly => RecordsRepository.isIotSensorSubmodule(
        widget.moduleKey,
        widget.submoduleKey,
      );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final items = _readOnly
          ? await RecordsRepository.listIotSubmodule(
              widget.submoduleKey,
              query: _searchCtrl.text,
            )
          : await RecordsRepository.list(
              widget.moduleKey,
              widget.submoduleKey,
              query: _searchCtrl.text,
            );
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _onSearch(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _load);
  }

  Future<void> _openForm([RecordItem? item]) async {
    if (_readOnly) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          moduleKey: widget.moduleKey,
          submoduleKey: widget.submoduleKey,
          existing: item,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _delete(RecordItem item) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Eliminar registro',
      message: '¿Deseas eliminar "${item.title}"? Esta acción no se puede deshacer.',
    );
    if (!ok) return;
    await RecordsRepository.delete(item);
    if (!mounted) return;
    setState(() => _items.removeWhere((e) => e.id == item.id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registro eliminado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spec = _spec;
    final dark = AppTheme.isDark(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(spec.label),
        actions: [
          if (_items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (dark ? AppTheme.mint : AppTheme.primary).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_items.length}',
                    style: TextStyle(
                      color: dark ? AppTheme.mint : AppTheme.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nuevo'),
            ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Buscar en ${spec.label.toLowerCase()}…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              _load();
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                        ? EmptyState(
                            icon: spec.icon,
                            title: _searchCtrl.text.isEmpty
                                ? 'Aún no hay registros'
                                : 'Sin resultados',
                            message: _searchCtrl.text.isEmpty
                                ? spec.description
                                : 'Prueba con otra palabra de búsqueda.',
                            actionLabel:
                                _searchCtrl.text.isEmpty && !_readOnly
                                    ? 'Crear registro'
                                    : null,
                            onAction: _searchCtrl.text.isEmpty && !_readOnly
                                ? () => _openForm()
                                : null,
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: _items.length,
                              itemBuilder: (context, index) {
                                final item = _items[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: _RecordCard(
                                    item: item,
                                    spec: spec,
                                    readOnly: _readOnly,
                                    onTap: () => _openForm(item),
                                    onDelete: () => _delete(item),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  final RecordItem item;
  final SubmoduleSpec spec;
  final bool readOnly;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RecordCard({
    required this.item,
    required this.spec,
    this.readOnly = false,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final accent = dark ? AppTheme.mint : AppTheme.primary;
    final photo = item.photo;
    final hasPhoto = photo != null && photo.isNotEmpty;

    final chips = <Widget>[];
    for (final field in spec.fields) {
      if (chips.length >= 2) break;
      if (field.type == FieldType.photo) continue;
      final value = item.data[field.key];
      if (value == null || value.toString().trim().isEmpty) continue;
      chips.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${field.label}: ${value.toString()}',
            style: TextStyle(fontSize: 10.5, color: accent, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: hasPhoto
                ? Image.file(
                    File(photo),
                    width: 58,
                    height: 58,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _thumbPlaceholder(accent),
                  )
                : _thumbPlaceholder(accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                      ),
                    ),
                    if (!readOnly)
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        iconSize: 20,
                        onSelected: (value) {
                          if (value == 'edit') onTap();
                          if (value == 'delete') onDelete();
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Editar')),
                          PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                        ],
                      ),
                  ],
                ),
                if (item.description.isNotEmpty)
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: chips),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.schedule_rounded, size: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                    const SizedBox(width: 4),
                    Text(
                      AppUtils.diasDesde(item.updatedAt.toIso8601String()),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbPlaceholder(Color accent) => Container(
        width: 58,
        height: 58,
        color: accent.withValues(alpha: 0.1),
        child: Icon(spec.icon, color: accent, size: 26),
      );
}
