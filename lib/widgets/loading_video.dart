import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class LoadingVideo extends StatefulWidget {
  const LoadingVideo({super.key, this.size});

  final double? size;

  @override
  State<LoadingVideo> createState() => _LoadingVideoState();
}

class _LoadingVideoState extends State<LoadingVideo> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    _controller = VideoPlayerController.asset('lib/app/loading.webm');
    await _controller.initialize();
    _controller.setLooping(true);
    _controller.play();
    if (mounted) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return SizedBox(
        width: widget.size ?? 100,
        height: widget.size ?? 100,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_controller.value.isInitialized) {
      return SizedBox(
        width: widget.size ?? 100,
        height: widget.size ?? 100,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return SizedBox(
      width: widget.size ?? 100,
      height: widget.size ?? 100,
      child: AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: VideoPlayer(_controller),
      ),
    );
  }
}

