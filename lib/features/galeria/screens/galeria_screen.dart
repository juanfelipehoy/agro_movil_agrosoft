import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../providers/galeria_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';

class GaleriaScreen extends StatelessWidget {
  const GaleriaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Galería de Fotos')),
      body: Consumer<GaleriaProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
          if (provider.fotos.isEmpty) return _EmptyGaleria(onAdd: () => _pickImage(context, provider));
          return RefreshIndicator(
            color: AppTheme.primaryGreen,
            onRefresh: provider.load,
            child: GridView.builder(
              padding: const EdgeInsets.all(4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 3,
                mainAxisSpacing: 3,
              ),
              itemCount: provider.fotos.length,
              itemBuilder: (_, i) => _FotoThumb(foto: provider.fotos[i]),
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'galeria_gallery',
            onPressed: () => _pickImage(context, context.read<GaleriaProvider>(), fromCamera: false),
            backgroundColor: AppTheme.lightGreen,
            child: const Icon(Icons.photo_library_outlined),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            heroTag: 'galeria_camera',
            onPressed: () => _pickImage(context, context.read<GaleriaProvider>(), fromCamera: true),
            child: const Icon(Icons.camera_alt_outlined),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, GaleriaProvider provider, {bool fromCamera = true}) async {
    final picker = ImagePicker();
    final XFile? file = fromCamera
        ? await picker.pickImage(source: ImageSource.camera, imageQuality: 80)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (file == null || !context.mounted) return;

    // Guardar en directorio local de la app
    final appDir = await getApplicationDocumentsDirectory();
    final fotosDir = Directory(p.join(appDir.path, 'fotos'));
    if (!fotosDir.existsSync()) fotosDir.createSync(recursive: true);

    final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(file.path)}';
    final destPath = p.join(fotosDir.path, fileName);
    await File(file.path).copy(destPath);

    await provider.addFoto(destPath);
  }
}

class _FotoThumb extends StatelessWidget {
  final dynamic foto; // FotoItem
  const _FotoThumb({required this.foto});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => _FotoViewer(foto: foto)),
      ),
      child: Hero(
        tag: 'foto_${foto.id}',
        child: Image.file(
          foto.file,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: AppTheme.cardBorder,
            child: const Icon(Icons.broken_image_outlined, color: AppTheme.textLight),
          ),
        ),
      ),
    );
  }
}

class _FotoViewer extends StatelessWidget {
  final dynamic foto;
  const _FotoViewer({required this.foto});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          foto.titulo ?? AppUtils.formatDate(foto.fecha),
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.white),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Eliminar foto'),
                  content: const Text('¿Eliminar esta foto permanentemente?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Eliminar', style: TextStyle(color: AppTheme.danger)),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await context.read<GaleriaProvider>().delete(foto);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Hero(
          tag: 'foto_${foto.id}',
          child: InteractiveViewer(
            child: Image.file(foto.file, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _EmptyGaleria extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyGaleria({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_library_outlined, size: 64, color: AppTheme.textLight),
            const SizedBox(height: 16),
            Text('Sin fotos', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Toma fotos de tus cultivos o cárgalas desde la galería.', style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.camera_alt), label: const Text('Tomar foto')),
          ],
        ),
      ),
    );
  }
}
