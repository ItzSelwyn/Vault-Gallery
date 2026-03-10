import 'dart:io';
import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../models/media_item.dart';
import '../../core/storage/video_thumbnail_service.dart';
import 'media_viewer_screen.dart';
import 'video_player_screen.dart';
import 'select_media_screen.dart';


class TagGalleryScreen extends StatefulWidget {
  final int tagId;
  final String tagName;

  const TagGalleryScreen({
    super.key,
    required this.tagId,
    required this.tagName,
  });

  @override
  State<TagGalleryScreen> createState() => _TagGalleryScreenState();
}

class _TagGalleryScreenState extends State<TagGalleryScreen> {
  List<MediaItem> media = [];

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  Future<void> _loadMedia() async {
    final records = await AppDatabase.getMediaByTag(widget.tagId);

    if (!mounted) return;

    setState(() {
      media = records
          .map(
            (e) => MediaItem(
              id: e['id'] as int,
              path: e['file_path'] as String,
              isVideo: e['is_video'] == 1,
            ),
          )
          .toList();
    });
  }

  void _renameTag() {
    final controller = TextEditingController(text: widget.tagName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename tag'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Tag name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) return;

              await AppDatabase.renameTag(widget.tagId, newName);

              if (!mounted) return;
              Navigator.pop(context);
              Navigator.pop(context); // go back to home
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _removeFromTag(MediaItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remove from tag'),
        content: const Text(
          'This will remove the media from this tag only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await AppDatabase.removeTagFromMedia(item.id, widget.tagId);
    _loadMedia();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tagName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _renameTag(),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SelectMediaScreen(tagId: widget.tagId),
                ),
              );
              if (updated == true) {
                _loadMedia();
              }
            },
          ),
        ],
      ),

      body: media.isEmpty
          ? const Center(child: Text('No media'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: media.length,
              itemBuilder: (context, index) {
                final item = media[index];

                return GestureDetector(
                  onTap: () {
                    final item = media[index];

                    if (item.isVideo) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPlayerScreen(path: item.path),
                        ),
                      );
                    } else {
                      final imagesOnly = media.where((m) => !m.isVideo).toList();
                      final imageIndex = imagesOnly.indexOf(item);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MediaViewerScreen(
                            media: imagesOnly,
                            initialIndex: imageIndex,
                          ),
                        ),
                      );
                    }
                  },
                  onLongPress: () => _removeFromTag(item),
                  child: item.isVideo
                    ? FutureBuilder<File>(
                        future: VideoThumbnailService.getThumbnail(item.path),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done &&
                              snapshot.hasData) {
                            return Stack(
                              children: [
                                Positioned.fill(
                                  child: Image.file(
                                    snapshot.data!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const Center(
                                  child: Icon(
                                    Icons.play_circle_fill,
                                    color: Colors.white,
                                    size: 40,
                                  ),
                                ),
                              ],
                            );
                          }

                          return Container(
                            color: Colors.black,
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          );
                        },
                      )
                    : Image.file(
                        File(item.path),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.black,
                            child: const Center(
                              child: Icon(Icons.broken_image, color: Colors.grey),
                            ),
                          );
                        },
                      ),

                );
              },
            ),
    );
  }
}
  