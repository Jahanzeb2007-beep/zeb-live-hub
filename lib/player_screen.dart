import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import 'm3u_parser.dart';

class PlayerScreen extends StatefulWidget {
  final List<Channel> channels;
  final int index;
  const PlayerScreen({super.key, required this.channels, required this.index});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  static const String _failMsg =
      'یہ چینل اس وقت نہیں چل رہا۔ دوبارہ کوشش کریں یا کوئی دوسرا چینل منتخب کریں۔';

  late int _index;
  VideoPlayerController? _vc;
  ChewieController? _cc;
  String? _error;
  bool _loading = true;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.index;
    _play();
  }

  @override
  void dispose() {
    _gen++;
    _cc?.dispose();
    _vc?.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final gen = ++_gen;
    final oldCc = _cc;
    final oldVc = _vc;

    setState(() {
      _cc = null;
      _vc = null;
      _loading = true;
      _error = null;
    });
    await WidgetsBinding.instance.endOfFrame;
    oldCc?.dispose();
    await oldVc?.dispose();
    if (!mounted || gen != _gen) return;

    final ch = widget.channels[_index];
    final vc = VideoPlayerController.networkUrl(
      Uri.parse(ch.url),
      httpHeaders: ch.headers,
    );

    try {
      await vc.initialize().timeout(const Duration(seconds: 30));
    } catch (_) {
      await vc.dispose();
      if (!mounted || gen != _gen) return;
      setState(() {
        _loading = false;
        _error = _failMsg;
      });
      return;
    }

    if (!mounted || gen != _gen) {
      await vc.dispose();
      return;
    }

    vc.addListener(() {
      if (vc.value.hasError && mounted && gen == _gen && _error == null) {
        setState(() => _error = _failMsg);
      }
    });

    final ratio = vc.value.aspectRatio;
    final cc = ChewieController(
      videoPlayerController: vc,
      autoPlay: true,
      isLive: true,
      aspectRatio: ratio > 0 ? ratio : 16 / 9,
      allowFullScreen: true,
      allowMuting: true,
      allowedScreenSleep: false,
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
      deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp],
      errorBuilder: (context, message) => const Center(
        child: Text(_failMsg, textAlign: TextAlign.center),
      ),
    );

    setState(() {
      _vc = vc;
      _cc = cc;
      _loading = false;
    });
  }

  void _go(int step) {
    final n = widget.channels.length;
    _index = (_index + step + n) % n;
    _play();
  }

  Widget _video() {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 36),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    if (_loading || _cc == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Chewie(controller: _cc!);
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.channels[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(ch.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(color: Colors.black, child: _video()),
          ),
          ListTile(
            title: Text(ch.name),
            subtitle: ch.group.isEmpty ? null : Text(ch.group),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _go(-1),
                    icon: const Icon(Icons.skip_previous),
                    label: const Text('پچھلا'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _play,
                    icon: const Icon(Icons.refresh),
                    label: const Text('دوبارہ'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _go(1),
                    icon: const Icon(Icons.skip_next),
                    label: const Text('اگلا'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
