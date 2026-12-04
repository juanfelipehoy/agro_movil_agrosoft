import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../constants/app_constants.dart';

class MediaService {
  MediaService._();

  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImage({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: AppConstants.maxImageQuality,
      maxWidth: 1600,
    );
    if (file == null) return null;
    return saveImage(file.path);
  }

  static Future<String> saveImage(String sourcePath) async {
    final documents = await getApplicationDocumentsDirectory();
    final folder = Directory(
      p.join(documents.path, AppConstants.fotosDirectoryName),
    );
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final extension = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath).toLowerCase();
    final name = 'img_${DateTime.now().microsecondsSinceEpoch}$extension';
    final destination = File(p.join(folder.path, name));
    await File(sourcePath).copy(destination.path);
    return destination.path;
  }

  static Future<void> deleteImage(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Si el archivo ya no existe, no es un error para el usuario.
    }
  }
}
