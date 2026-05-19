import 'package:flutter/material.dart';
import 'package:flutter_packed_alpha_video/flutter_packed_alpha_video.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Packed Alpha Video',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A68A)),
        useMaterial3: true,
      ),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final AlphaVideoController _controller = AlphaVideoController();
  bool _ready = false;
  bool _playing = false;
  bool _looping = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.value.addListener(_syncControllerState);
  }

  @override
  void dispose() {
    _controller.value.removeListener(_syncControllerState);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: _CheckerboardBackground()),
          const Positioned.fill(child: _DemoProductSurface()),
          Positioned.fill(
            child: IgnorePointer(
              child: AlphaVideoView.asset(
                'assets/effects/sample_top_bottom_alpha.mp4',
                controller: _controller,
                autoPlay: true,
                fit: BoxFit.contain,
                onInitialized: () {
                  if (mounted) {
                    setState(() => _ready = true);
                  }
                },
                onCompleted: () {
                  if (mounted) {
                    setState(() => _playing = false);
                  }
                },
                onError: (error) {
                  if (mounted) {
                    setState(() => _error = error.toString());
                  }
                },
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: _PlaybackBar(
              ready: _ready,
              playing: _playing,
              looping: _looping,
              error: _error,
              onPlayPause: _togglePlayback,
              onStop: _stop,
              onReplay: _replay,
              onToggleLoop: _toggleLooping,
            ),
          ),
        ],
      ),
    );
  }

  void _syncControllerState() {
    if (!mounted) {
      return;
    }

    final value = _controller.currentValue;
    setState(() {
      _ready = value.isInitialized;
      _playing = value.isPlaying;
      _error = value.errorDescription;
    });
  }

  Future<void> _togglePlayback() async {
    if (!_ready) {
      return;
    }
    if (_playing) {
      await _controller.pause();
    } else {
      await _controller.play();
    }
  }

  Future<void> _stop() async {
    if (_ready) {
      await _controller.stop();
    }
  }

  Future<void> _replay() async {
    if (!_ready) {
      return;
    }
    await _controller.seekTo(Duration.zero);
    await _controller.play();
  }

  Future<void> _toggleLooping() async {
    if (!_ready) {
      return;
    }
    final nextLooping = !_looping;
    await _controller.setLooping(nextLooping);
    if (mounted) {
      setState(() => _looping = nextLooping);
    }
  }
}

class _DemoProductSurface extends StatelessWidget {
  const _DemoProductSurface();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF12312D),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.bolt, color: Colors.white),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Live Commerce',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.shopping_bag_outlined),
                  tooltip: 'Cart',
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xE0FFFFFF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0x1F000000)),
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F1ED),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 96,
                            color: Color(0xFF0E6F61),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Flash deal bundle',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'New subscriber offer is active for the next live segment.',
                      style: TextStyle(
                        color: const Color(0xA8000000),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaybackBar extends StatelessWidget {
  const _PlaybackBar({
    required this.ready,
    required this.playing,
    required this.looping,
    required this.error,
    required this.onPlayPause,
    required this.onStop,
    required this.onReplay,
    required this.onToggleLoop,
  });

  final bool ready;
  final bool playing;
  final bool looping;
  final String? error;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final VoidCallback onReplay;
  final VoidCallback onToggleLoop;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xF0FFFFFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x1F000000)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            blurRadius: 24,
            color: Color(0x29000000),
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: <Widget>[
            IconButton(
              onPressed: ready ? onPlayPause : null,
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              tooltip: playing ? 'Pause' : 'Play',
            ),
            IconButton(
              onPressed: ready ? onStop : null,
              icon: const Icon(Icons.stop),
              tooltip: 'Stop',
            ),
            IconButton(
              onPressed: ready ? onReplay : null,
              icon: const Icon(Icons.replay),
              tooltip: 'Replay',
            ),
            IconButton(
              onPressed: ready ? onToggleLoop : null,
              color: looping ? Theme.of(context).colorScheme.primary : null,
              icon: const Icon(Icons.repeat),
              tooltip: 'Loop',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error ?? (ready ? 'Ready' : 'Initializing'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: error == null
                      ? const Color(0x9E000000)
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckerboardBackground extends StatelessWidget {
  const _CheckerboardBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CheckerboardPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _CheckerboardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const tileSize = 24.0;
    final light = Paint()..color = const Color(0xFFF4F6F5);
    final dark = Paint()..color = const Color(0xFFE1E7E4);

    for (var y = 0.0; y < size.height; y += tileSize) {
      for (var x = 0.0; x < size.width; x += tileSize) {
        final useDark = ((x / tileSize).floor() + (y / tileSize).floor()).isOdd;
        canvas.drawRect(
          Rect.fromLTWH(x, y, tileSize, tileSize),
          useDark ? dark : light,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
