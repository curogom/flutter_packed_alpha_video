import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'alpha_video_controller.dart';
import 'alpha_video_layout.dart';
import 'alpha_video_value.dart';

class AlphaVideoView extends StatefulWidget {
  const AlphaVideoView.asset(
    String assetPath, {
    super.key,
    this.controller,
    this.autoPlay = false,
    this.loop = false,
    this.fit = BoxFit.contain,
    this.layout = AlphaVideoLayout.topBottom,
    this.onInitialized,
    this.onCompleted,
    this.onError,
    this.package,
  }) : _source = assetPath,
       _sourceType = _AlphaVideoViewSourceType.asset;

  const AlphaVideoView.file(
    String filePath, {
    super.key,
    this.controller,
    this.autoPlay = false,
    this.loop = false,
    this.fit = BoxFit.contain,
    this.layout = AlphaVideoLayout.topBottom,
    this.onInitialized,
    this.onCompleted,
    this.onError,
  }) : _source = filePath,
       _sourceType = _AlphaVideoViewSourceType.file,
       package = null;

  final AlphaVideoController? controller;
  final bool autoPlay;
  final bool loop;
  final BoxFit fit;
  final AlphaVideoLayout layout;
  final VoidCallback? onInitialized;
  final VoidCallback? onCompleted;
  final ValueChanged<Object>? onError;
  final String? package;

  final String _source;
  final _AlphaVideoViewSourceType _sourceType;

  @override
  State<AlphaVideoView> createState() => _AlphaVideoViewState();
}

class _AlphaVideoViewState extends State<AlphaVideoView> {
  late AlphaVideoController _controller;
  late bool _ownsController;
  bool _completedSent = false;

  @override
  void initState() {
    super.initState();
    _attachController();
    _initialize();
  }

  @override
  void didUpdateWidget(covariant AlphaVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget._source != widget._source ||
        oldWidget._sourceType != widget._sourceType ||
        oldWidget.layout != widget.layout) {
      _detachController();
      _attachController();
      _initialize();
    } else if (oldWidget.loop != widget.loop &&
        _controller.currentValue.isInitialized) {
      _controller.setLooping(widget.loop);
    }
  }

  @override
  void dispose() {
    _detachController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AlphaVideoValue>(
      valueListenable: _controller.value,
      builder: (context, value, child) {
        final textureId = _controller.textureId;
        final surface = value.isInitialized && textureId != null
            ? Texture(textureId: textureId)
            : const _AlphaVideoPlaceholder();

        return _FittedAlphaVideoSurface(
          fit: widget.fit,
          sourceSize: value.size == Size.zero
              ? const Size(320, 180)
              : value.size,
          child: surface,
        );
      },
    );
  }

  void _attachController() {
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AlphaVideoController();
    _controller.value.addListener(_handleValueChanged);

    if (_controller.currentValue.isInitialized) {
      return;
    }

    switch (widget._sourceType) {
      case _AlphaVideoViewSourceType.asset:
        _controller.setAssetSource(
          widget._source,
          layout: widget.layout,
          loop: widget.loop,
          package: widget.package,
        );
      case _AlphaVideoViewSourceType.file:
        _controller.setFileSource(
          widget._source,
          layout: widget.layout,
          loop: widget.loop,
        );
    }
  }

  void _detachController() {
    _controller.value.removeListener(_handleValueChanged);
    if (_ownsController) {
      _controller.dispose();
    }
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      if (!mounted) {
        return;
      }
      widget.onInitialized?.call();
      if (widget.autoPlay) {
        await _controller.play();
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      widget.onError?.call(error);
    }
  }

  void _handleValueChanged() {
    final value = _controller.currentValue;
    final completed =
        value.duration > Duration.zero &&
        value.position >= value.duration &&
        !value.isPlaying;

    if (completed && !_completedSent) {
      _completedSent = true;
      widget.onCompleted?.call();
    } else if (!completed) {
      _completedSent = false;
    }
  }
}

enum _AlphaVideoViewSourceType { asset, file }

class _FittedAlphaVideoSurface extends StatelessWidget {
  const _FittedAlphaVideoSurface({
    required this.fit,
    required this.sourceSize,
    required this.child,
  });

  final BoxFit fit;
  final Size sourceSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : sourceSize.width;
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : sourceSize.height;

        return SizedBox(
          width: width,
          height: height,
          child: ClipRect(
            child: FittedBox(
              fit: fit,
              child: SizedBox(
                width: math.max(1.0, sourceSize.width),
                height: math.max(1.0, sourceSize.height),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AlphaVideoPlaceholder extends StatelessWidget {
  const _AlphaVideoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AlphaVideoPlaceholderPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _AlphaVideoPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final shortestSide = math.min(size.width, size.height);
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(8, shortestSide * 0.08)
      ..shader = const SweepGradient(
        colors: <Color>[
          Color(0x00FF4D6D),
          Color(0xCCFF4D6D),
          Color(0xCC00C2A8),
          Color(0x0000C2A8),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawCircle(center, shortestSide * 0.28, ringPaint);

    final particlePaint = Paint()..color = const Color(0x99FFFFFF);
    for (var i = 0; i < 10; i += 1) {
      final angle = i * math.pi * 0.2;
      final radius = shortestSide * (0.18 + (i % 3) * 0.08);
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      canvas.drawCircle(point, 2 + (i % 4), particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
