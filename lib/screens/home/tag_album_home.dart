import 'dart:io';
import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../core/storage/video_thumbnail_service.dart';
import '../../screens/gallery/tag_gallery_screen.dart';
import '../../screens/gallery/all_media_screen.dart';

class TagAlbumHome extends StatefulWidget {
  const TagAlbumHome({super.key});

  @override
  State<TagAlbumHome> createState() => _TagAlbumHomeState();
}

class _TagAlbumHomeState extends State<TagAlbumHome> {
  List<Map<String, dynamic>> tags = [];

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    final result = await AppDatabase.getTagsWithCover();
    if (!mounted) return;
    setState(() => tags = result);
  }

  bool _isVideo(String path) {
    final p = path.toLowerCase();
    return p.endsWith('.mp4') ||
        p.endsWith('.mov') ||
        p.endsWith('.mkv') ||
        p.endsWith('.avi') ||
        p.endsWith('.webm') ||
        p.endsWith('.3gp');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vault Gallery')),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AllMediaScreen()),
          );
          _loadTags();
        },
        child: const Icon(Icons.add),
      ),

      body: tags.isEmpty
          ? const Center(child: Text('No tags yet'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
              ),
              itemCount: tags.length,
              itemBuilder: (context, index) {
                final tag = tags[index];
                final String? coverPath = tag['cover'];

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TagGalleryScreen(
                          tagId: tag['id'] as int,
                          tagName: tag['name'] as String,
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // 🖼️ / 🎥 COVER
                        Positioned.fill(
                          child: coverPath == null
                              ? Container(color: Colors.grey.shade900)
                              : _isVideo(coverPath)
                                  ? FutureBuilder<File>(
                                      future: VideoThumbnailService
                                          .getThumbnail(coverPath),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                                ConnectionState.done &&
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
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2),
                                          ),
                                        );
                                      },
                                    )
                                  : Image.file(
                                      File(coverPath),
                                      fit: BoxFit.cover,
                                    ),
                        ),

                        // 🌑 Gradient overlay
                        Positioned.fill(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black87,
                                  Colors.transparent
                                ],
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                              ),
                            ),
                          ),
                        ),

                        // 🏷️ Tag name + count
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tag['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('${tag['count']} items'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
