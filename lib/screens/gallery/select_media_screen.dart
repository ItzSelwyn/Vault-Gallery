import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/database/app_database.dart';
import '../../models/media_item.dart';
import '../../core/storage/video_thumbnail_service.dart';


class SelectMediaScreen extends StatefulWidget {
  final int tagId;

  const SelectMediaScreen({super.key, required this.tagId});

  @override
  State<SelectMediaScreen> createState() => _SelectMediaScreenState();
}

class _SelectMediaScreenState extends State<SelectMediaScreen> {
  List<MediaItem> media = [];
  final Set<int> selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadMedia();
  }

  Future<void> _loadMedia() async {
    final records = await AppDatabase.getAllMedia();
    setState(() {
      media = records
          .map((e) => MediaItem(
                id: e['id'] as int,
                path: e['file_path'],
                isVideo: e['is_video'] == 1,
              ))
          .toList();
    });
  }

  Future<void> _applyTag() async {
    for (final id in selectedIds) {
      await AppDatabase.tagMedia(id, widget.tagId);
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select media (${selectedIds.length})'),
        actions: [
          TextButton(
            onPressed: selectedIds.isEmpty ? null : _applyTag,
            child: const Text('Done'),
          )
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: media.length,
        itemBuilder: (context, index) {
          final item = media[index];
          final selected = selectedIds.contains(item.id);

          return GestureDetector(
            onTap: () {
              setState(() {
                selected
                    ? selectedIds.remove(item.id)
                    : selectedIds.add(item.id);
              });
            },
            child: Stack(
              children: [
                Positioned.fill(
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
                                      size: 32,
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
                ),
                if (selected)
                  Container(
                    color: Colors.black45,
                    child: const Center(
                      child: Icon(Icons.check_circle,
                          color: Colors.white, size: 32),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
