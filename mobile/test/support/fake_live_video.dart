import 'dart:async';

import 'package:lumemor/viewer/live_video.dart';
import 'package:material_ui/material_ui.dart';

/// The test host's verdict on a motion: a deterministic stand-in that reports
/// progress on a timer instead of decoding a stream. The real player needs
/// platform codecs and a network the widget tests do not have.
Widget fakeLiveVideo({
  required Uri url,
  required Map<String, String> headers,
  required ValueChanged<double> onProgress,
  required VoidCallback onFinished,
  required VoidCallback onFailed,
}) => FakeLiveVideo(
  url: url,
  headers: headers,
  onProgress: onProgress,
  onFinished: onFinished,
  onFailed: onFailed,
);

final LiveVideoBuilder fakeLiveVideoBuilder = fakeLiveVideo;

class FakeLiveVideo extends StatefulWidget {
  const FakeLiveVideo({
    super.key,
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
  State<FakeLiveVideo> createState() => _FakeLiveVideoState();
}

class _FakeLiveVideoState extends State<FakeLiveVideo> {
  Timer? _timer;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      _progress = (_progress + .1).clamp(0.0, 1.0);
      widget.onProgress(_progress);
      if (_progress >= 1) {
        _timer?.cancel();
        _timer = null;
        widget.onFinished();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF101018),
    child: Center(
      child: Text(
        widget.url.path,
        style: const TextStyle(fontSize: 10, color: Color(0xFFF5EFE2)),
      ),
    ),
  );
}
