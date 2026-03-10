import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../models/media_item.dart';

class MediaViewerScreen extends StatefulWidget {
  final List<MediaItem> media;
  final int initialIndex;

  const MediaViewerScreen({
    super.key,
    required this.media,
    required this.initialIndex,
  });

  @override
  State<MediaViewerScreen> createState() => _MediaViewerScreenState();
}

class _MediaViewerScreenState extends State<MediaViewerScreen> {
  late PageController _pageController;
  VideoPlayerController? _videoController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
    _loadControllerForIndex(_currentIndex);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _loadControllerForIndex(int index) async {
    _videoController?.dispose();
    _videoController = null;

    final item = widget.media[index];
    if (!item.isVideo) return;

    final controller = VideoPlayerController.file(File(item.path));
    await controller.initialize();
    controller.play();

    if (!mounted) return;

    setState(() {
      _videoController = controller;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.media.length,
        onPageChanged: (index) {
          setState(() => _currentIndex = index);
          _loadControllerForIndex(index);
        },
        itemBuilder: (context, index) {
          final item = widget.media[index];

          // 🎥 VIDEO VIEW
          if (item.isVideo) {
            if (_videoController == null ||
                !_videoController!.value.isInitialized ||
                index != _currentIndex) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            return Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _videoController!.value.isPlaying
                        ? _videoController!.pause()
                        : _videoController!.play();
                  });
                },
                child: AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: VideoPlayer(_videoController!),
                ),
              ),
            );
          }

          // 📸 IMAGE VIEW
          return InteractiveViewer(
            child: Center(
              child: Image.file(
                File(item.path),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.broken_image,
                    color: Colors.grey,
                    size: 48,
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
