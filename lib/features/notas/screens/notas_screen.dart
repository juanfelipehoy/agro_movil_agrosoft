import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notas_provider.dart';
import '../models/nota.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class NotasScreen extends StatelessWidget {
  const NotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Notas')),
      body: Consumer<NotasProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          if (provider.notas.isEmpty) return _EmptyNotas(onAdd: () => _openEditor(context));
          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.load,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: provider.notas.length,
                itemBuilder: (_, i) => _NotaCard(nota: provider.notas[i]),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'notas_fab',
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openEditor(BuildContext context, [Nota? nota]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NotaEditorScreen(nota: nota)),
    );
  }
}

class _NotaCard extends StatelessWidget {
  final Nota nota;
  const _NotaCard({required this.nota});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NotaEditorScreen(nota: nota)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Color(nota.color),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    nota.titulo,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 16, color: AppTheme.textLight),
                  onSelected: (v) {
                    if (v == 'delete') context.read<NotasProvider>().delete(nota.id!);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete_outline, color: AppTheme.danger, size: 16),
                        SizedBox(width: 8),
                        Text('Eliminar', style: TextStyle(color: AppTheme.danger, fontSize: 13)),
                      ]),
                    ),
                  ],
                ),
              ],
            ),
            if (nota.contenido != null) ...[
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  nota.contenido!,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textMedium, height: 1.4),
                  overflow: TextOverflow.fade,
                ),
              ),
            ] else
              const Spacer(),
            const SizedBox(height: 8),
            Text(
              AppUtils.diasDesde(nota.updatedAt),
              style: const TextStyle(fontSize: 10, color: AppTheme.textLight),
            ),
          ],
        ),
      ),
    );
  }
}

class NotaEditorScreen extends StatefulWidget {
  final Nota? nota;
  const NotaEditorScreen({super.key, this.nota});

  @override
  State<NotaEditorScreen> createState() => _NotaEditorScreenState();
}

class _NotaEditorScreenState extends State<NotaEditorScreen> {
  late TextEditingController _tituloCtrl;
  late TextEditingController _contenidoCtrl;
  int _color = Nota.coloresDisponibles[0];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tituloCtrl = TextEditingController(text: widget.nota?.titulo ?? '');
    _contenidoCtrl = TextEditingController(text: widget.nota?.contenido ?? '');
    _color = widget.nota?.color ?? Nota.coloresDisponibles[0];
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _contenidoCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_tituloCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final now = AppUtils.nowIso();
    final nota = Nota(
      id: widget.nota?.id,
      titulo: _tituloCtrl.text.trim(),
      contenido: _contenidoCtrl.text.trim().isEmpty ? null : _contenidoCtrl.text.trim(),
      color: _color,
      createdAt: widget.nota?.createdAt ?? now,
      updatedAt: now,
    );
    await context.read<NotasProvider>().save(nota);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(_color),
      appBar: AppBar(
        backgroundColor: Color(_color),
        elevation: 0,
        title: const Text('Nota'),
        actions: [
          if (_saving)
            const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
          else
            TextButton(onPressed: _save, child: const Text('Guardar')),
          if (widget.nota != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
              onPressed: () async {
                await context.read<NotasProvider>().delete(widget.nota!.id!);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(
                hintText: 'Título...',
                border: InputBorder.none,
                filled: false,
              ),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              textCapitalization: TextCapitalization.sentences,
            ),
            const Divider(),
            Expanded(
              child: TextField(
                controller: _contenidoCtrl,
                decoration: const InputDecoration(
                  hintText: 'Escribe tu nota aquí...',
                  border: InputBorder.none,
                  filled: false,
                ),
                maxLines: null,
                expands: true,
                style: const TextStyle(fontSize: 16, height: 1.6),
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(height: 12),
            // Selector de color
            SizedBox(
              height: 32,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: Nota.coloresDisponibles.map((c) => GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 32,
                    height: 32,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == c ? AppTheme.primaryGreen : AppTheme.cardBorder,
                        width: _color == c ? 3 : 1,
                      ),
                    ),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _EmptyNotas extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyNotas({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sticky_note_2_outlined, size: 64, color: AppTheme.textLight),
            const SizedBox(height: 16),
            Text('Sin notas', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Guarda recordatorios, ideas o compras pendientes.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Nueva nota')),
          ],
        ),
      ),
    );
  }
}
