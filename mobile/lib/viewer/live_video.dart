import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// The viewer's motion seam: the widget that plays one stream.
///
/// A Live Photo's motion and a standalone video are both MP4s the contract
/// streams from `GET /assets/{id}/play`; decoding one needs a video engine.
/// The builder is a provider so widget tests can substitute a deterministic
/// fake -- the test host has no platform codecs, and a golden must never wait
/// on a network stream.
typedef LiveVideoBuilder = Widget Function({
  required Uri url,
  required Map<String, String> headers,
  required ValueChanged<double> onProgress,
  required VoidCallback onFinished,
  required VoidCallback onFailed,
});

final liveVideoBuilderProvider = Provider<LiveVideoBuilder>(
  (ref) => buildLiveVideo,
);

/// The shipped player: Flutter's own `video_player` over the contract's
/// stream, the bearer header attached the same way the thumbnails are.
Widget buildLiveVideo({
  required Uri url,
  required Map<String, String> headers,
  required ValueChanged<double> onProgress,
  required VoidCallback onFinished,
  required VoidCallback onFailed,
}) => _LiveVideo(
  url: url,
  headers: headers,
  onProgress: onProgress,
  onFinished: onFinished,
  onFailed: onFailed,
);

class _LiveVideo extends StatefulWidget {
  const _LiveVideo({
    required this.url,
    required this.headers,
    required this.onProgress,
    required this.onFinished,
    required this.onFailed,
  });

  final Uri url;
  final Map<String, String> headers;
  final ValueChanged<double> onProgress;
  final VoidCallback onFinished;
  final VoidCallback onFailed;

  @override
  State<_LiveVideo> createState() => _LiveVideoState();
}

class _LiveVideoState extends State<_LiveVideo> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final controller = VideoPlayerController.networkUrl(
      widget.url,
      httpHeaders: widget.headers,
    );
    _controller = controller;
    controller.addListener(_tick);
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _ready = true);
      await controller.setLooping(false);
      await controller.play();
    } catch (_) {
      // A stream the instance has not produced yet (the contract's
      // `ASSET_NOT_READY`) or a network that cannot reach it: the stage keeps
      // the still and says so.
      if (mounted) widget.onFailed();
    }
  }

  void _tick() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final duration = controller.value.duration;
    if (duration > Duration.zero) {
      widget.onProgress(
        (controller.value.position.inMilliseconds / duration.inMilliseconds)
            .clamp(0.0, 1.0),
      );
    }
    if (controller.value.isCompleted && !_finished) {
      _finished = true;
      widget.onFinished();
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    controller?.removeListener(_tick);
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (!_ready || controller == null) return const SizedBox.expand();
    final size = controller.value.size;
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: VideoPlayer(controller),
      ),
    );
  }
}
