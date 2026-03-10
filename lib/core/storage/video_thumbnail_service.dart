import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path/path.dart' as p;

class VideoThumbnailService {
  static Future<File> getThumbnail(String videoPath) async {
    final dir = await getApplicationDocumentsDirectory();
    final thumbDir = Directory(p.join(dir.path, 'thumbnails'));

    if (!await thumbDir.exists()) {
      await thumbDir.create(recursive: true);
    }

    final fileName =
        '${p.basenameWithoutExtension(videoPath)}.jpg';
    final thumbPath = p.join(thumbDir.path, fileName);

    final thumbFile = File(thumbPath);

    // Return cached thumbnail if exists
    if (await thumbFile.exists()) {
      return thumbFile;
    }

    final generated = await VideoThumbnail.thumbnailFile(
      video: videoPath,
      thumbnailPath: thumbDir.path,
      imageFormat: ImageFormat.JPEG,
      quality: 75,
    );

    return File(generated!);
  }
}
