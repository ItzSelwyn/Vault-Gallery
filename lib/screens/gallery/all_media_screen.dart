import 'dart:io';
import 'package:flutter/material.dart';

import '../../core/storage/media_storage.dart';
import '../../core/database/app_database.dart';
import '../../models/media_item.dart';
import '../../core/storage/video_thumbnail_service.dart';
import 'media_viewer_screen.dart';
import 'video_player_screen.dart';

class AllMediaScreen extends StatefulWidget {
  const AllMediaScreen({super.key});

  @override
  State<AllMediaScreen> createState() => _AllMediaScreenState();
}

class _AllMediaScreenState extends State<AllMediaScreen> {
  List<MediaItem> mediaFiles = [];

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  // 🔹 Load media ONLY from database
  Future<void> _loadMedia() async {
    final records = await AppDatabase.getAllMedia();

    if (!mounted) return;

    setState(() {
      mediaFiles = records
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

  // 🔹 Add media, then reload from DB
  Future<void> _addMedia() async {
    await MediaStorage.pickMedia();
    await _loadMedia();
  }

  // 🔹 Tag dialog (multi-label support)
void _showTagDialog(MediaItem media) async {
  final controller = TextEditingController();
  final existingTags =
      await AppDatabase.getTagIdsForMedia(media.id);

  if (!mounted) return;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Manage media'),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Existing tags
          if (existingTags.isNotEmpty) ...[
            const Text('Tags:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: existingTags.map((tag) {
                return Chip(
                  label: Text(tag['name']),
                  deleteIcon: const Icon(Icons.close),
                  onDeleted: () async {
                    await AppDatabase.removeTagFromMedia(
                      media.id,
                      tag['id'] as int,
                    );
                    if (!mounted) return;
                    Navigator.pop(context);
                    _loadMedia();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],

          // 🔹 Add tag
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Add new tag',
            ),
          ),
        ],
      ),

      actions: [
        // ➕ Add tag
        TextButton(
          onPressed: () async {
            final tagName = controller.text.trim();
            if (tagName.isEmpty) return;

            await AppDatabase.insertTag(tagName);
            final tagId = await AppDatabase.getTagId(tagName);

            if (tagId != null) {
              await AppDatabase.tagMedia(media.id, tagId);
            }

            if (!mounted) return;
            Navigator.pop(context);
            _loadMedia();
          },
          child: const Text('Add tag'),
        ),

        // 🗑️ DELETE MEDIA
        TextButton(
          onPressed: () async {
            Navigator.pop(context);

            final confirm = await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Delete media'),
                content: const Text(
                  'This will remove the file from the vault permanently.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );

            if (confirm != true) return;

            await MediaStorage.deleteFile(media.path);
            await AppDatabase.deleteMedia(media.id);

            if (!mounted) return;
            _loadMedia();
          },
          child: const Text(
            'Delete from vault',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Media'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addMedia,
          ),
        ],
      ),
      body: mediaFiles.isEmpty
          ? const Center(child: Text('No media yet'))
          : GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: mediaFiles.length,
              itemBuilder: (context, index) {
                final media = mediaFiles[index];

                return GestureDetector(
                  // 👆 TAP → FULL SCREEN VIEW
                  onTap: () {
                    if (media.isVideo) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPlayerScreen(path: media.path),
                        ),
                      );
                    } else {
                      final imagesOnly =
                          mediaFiles.where((m) => !m.isVideo).toList();
                      final imageIndex = imagesOnly.indexOf(media);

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
                  // 👆 LONG PRESS → TAG DIALOG
                  onLongPress: () => _showTagDialog(media),

                  child: media.isVideo
                    ? FutureBuilder<File>(
                        future: VideoThumbnailService.getThumbnail(media.path),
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
                        File(media.path),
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
