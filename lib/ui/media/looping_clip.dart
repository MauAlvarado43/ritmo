import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:video_player/video_player.dart';

import '../../data/api.dart';

/// A silent video that repeats, between two moments if they are given.
class LoopingClip extends StatefulWidget {
  const LoopingClip(
    this.source, {
    super.key,
    this.file = false,
    this.asset = false,
    this.start = 0,
    this.end,
    this.fit = BoxFit.cover,
  });
  final String source;

  /// It is in the phone, or comes with the app. Otherwise it is brought from the server and kept.
  final bool file, asset;
  final double start;
  final double? end;
  final BoxFit fit;
  @override
  State<LoopingClip> createState() => LoopingClipState();
}

class LoopingClipState extends State<LoopingClip> {
  VideoPlayerController? video;
  bool shown = false;
  Duration _t(double s) => Duration(milliseconds: (s * 1000).round());

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<VideoPlayerController> _controller() async {
    final options = VideoPlayerOptions(mixWithOthers: true);
    if (widget.asset) {
      return VideoPlayerController.asset(widget.source, videoPlayerOptions: options);
    }
    final file = widget.file
        ? File(widget.source)
        : await DefaultCacheManager().getSingleFile(
            Api.url(widget.source)!,
            key: widget.source.split('?').first,
          );
    return VideoPlayerController.file(file, videoPlayerOptions: options);
  }

  Future<void> _open() async {
    try {
      final v = await _controller();
      await v.initialize();
      if (!mounted) return await v.dispose();
      video = v;
      await v.setVolume(0);
      await v.setLooping(widget.end == null);
      if (widget.start > 0) await v.seekTo(_t(widget.start));
      if (widget.end != null) v.addListener(_loop);
      if (mounted && !MediaQuery.disableAnimationsOf(context)) await v.play();
      if (mounted) setState(() => shown = true);
    } catch (_) {
      // Without a connection the drawing underneath stays.
    }
  }

  bool _seeking = false;
  Future<void> _loop() async {
    final v = video;
    if (v == null || _seeking) return;
    final p = v.value.position;
    if (p >= _t(widget.end!) || (v.value.isCompleted)) {
      _seeking = true;
      await v.seekTo(_t(widget.start));
      await v.play();
      _seeking = false;
    }
  }

  void seek(double s) => video?.seekTo(_t(s));

  @override
  void didUpdateWidget(LoopingClip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.start != widget.start) seek(widget.start);
  }

  @override
  void dispose() {
    video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = video;
    if (v == null || !shown) return const SizedBox.shrink();
    return FittedBox(
      fit: widget.fit,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: v.value.size.width,
        height: v.value.size.height,
        child: VideoPlayer(v),
      ),
    );
  }
}
