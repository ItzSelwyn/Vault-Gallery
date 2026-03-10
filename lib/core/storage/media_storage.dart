import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../database/app_database.dart';


class MediaStorage {
  static final ImagePicker _picker = ImagePicker();

  static Future<List<File>> pickMedia() async {
    final List<XFile> files = await _picker.pickMultipleMedia();
    List<File> savedFiles = [];

    final appDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${appDir.path}/media');

    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }

    for (final file in files) {
      final newPath =
          '${mediaDir.path}/${DateTime.now().millisecondsSinceEpoch}_${file.name}';
      final newFile = await File(file.path).copy(newPath);
final path = file.path.toLowerCase();

final isVideo = path.endsWith('.mp4') ||
    path.endsWith('.mov') ||
    path.endsWith('.mkv') ||
    path.endsWith('.avi') ||
    path.endsWith('.webm') ||
    path.endsWith('.3gp');
    
      await AppDatabase.insertMedia(newFile.path, isVideo);
      savedFiles.add(newFile);

    }

    return savedFiles;
  }
  static Future<void> deleteFile(String path) async {
  final file = File(path);
  if (await file.exists()) {
    await file.delete();
  }
}
}
