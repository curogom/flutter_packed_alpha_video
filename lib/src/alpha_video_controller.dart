import 'package:flutter/foundation.dart';

import 'alpha_video_layout.dart';
import 'alpha_video_value.dart';
import 'method_channel_alpha_video.dart';

class AlphaVideoController {
  AlphaVideoController();

  AlphaVideoController.asset(
    String assetPath, {
    AlphaVideoLayout layout = AlphaVideoLayout.topBottom,
    bool loop = false,
    String? package,
  }) {
    setAssetSource(assetPath, layout: layout, loop: loop, package: package);
  }

  AlphaVideoController.file(
    String filePath, {
    AlphaVideoLayout layout = AlphaVideoLayout.topBottom,
    bool loop = false,
  }) {
    setFileSource(filePath, layout: layout, loop: loop);
  }

  final ValueNotifier<AlphaVideoValue> _value = ValueNotifier<AlphaVideoValue>(
    const AlphaVideoValue.uninitialized(),
  );

  _AlphaVideoSource? _source;
  int? _playerId;
  int? _textureId;
  bool _disposed = false;

  ValueListenable<AlphaVideoValue> get value => _value;

  AlphaVideoValue get currentValue => _value.value;

  int? get textureId => _textureId;

  bool get isDisposed => _disposed;

  void setAssetSource(
    String assetPath, {
    AlphaVideoLayout layout = AlphaVideoLayout.topBottom,
    bool loop = false,
    String? package,
  }) {
    _ensureNotDisposed();
    _ensureNotInitialized();
    _source = _AlphaVideoSource(
      sourceType: 'asset',
      source: assetPath,
      package: package,
      layout: layout,
      loop: loop,
    );
  }

  void setFileSource(
    String filePath, {
    AlphaVideoLayout layout = AlphaVideoLayout.topBottom,
    bool loop = false,
  }) {
    _ensureNotDisposed();
    _ensureNotInitialized();
    _source = _AlphaVideoSource(
      sourceType: 'file',
      source: filePath,
      layout: layout,
      loop: loop,
    );
  }

  Future<void> initialize() async {
    _ensureNotDisposed();
    if (_playerId != null) {
      return;
    }

    final source = _source;
    if (source == null) {
      throw StateError(
        'AlphaVideoController requires an asset or file source before initialize().',
      );
    }

    if (source.layout != AlphaVideoLayout.topBottom) {
      throw UnsupportedError(
        'Only AlphaVideoLayout.topBottom is implemented in the Android MVP.',
      );
    }

    try {
      final result = await MethodChannelAlphaVideo.instance.create(
        sourceType: source.sourceType,
        source: source.source,
        package: source.package,
        layout: source.layout,
        loop: source.loop,
      );

      _playerId = result.playerId;
      _textureId = result.textureId;
      _value.value = _value.value.copyWith(
        isInitialized: true,
        isPlaying: false,
        duration: result.duration,
        position: Duration.zero,
        size: result.size,
        errorDescription: null,
      );
    } catch (error) {
      _value.value = _value.value.copyWith(
        isInitialized: false,
        isPlaying: false,
        errorDescription: error.toString(),
      );
      rethrow;
    }
  }

  Future<void> play() async {
    final playerId = _requirePlayerId();
    await MethodChannelAlphaVideo.instance.play(playerId);
    _value.value = _value.value.copyWith(isPlaying: true);
  }

  Future<void> pause() async {
    final playerId = _requirePlayerId();
    await MethodChannelAlphaVideo.instance.pause(playerId);
    _value.value = _value.value.copyWith(isPlaying: false);
  }

  Future<void> stop() async {
    final playerId = _requirePlayerId();
    await MethodChannelAlphaVideo.instance.stop(playerId);
    _value.value = _value.value.copyWith(
      isPlaying: false,
      position: Duration.zero,
    );
  }

  Future<void> seekTo(Duration position) async {
    final playerId = _requirePlayerId();
    await MethodChannelAlphaVideo.instance.seekTo(playerId, position);
    _value.value = _value.value.copyWith(position: position);
  }

  Future<void> setLooping(bool looping) async {
    final playerId = _requirePlayerId();
    await MethodChannelAlphaVideo.instance.setLooping(playerId, looping);
    _source = _source?.copyWith(loop: looping);
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }

    final playerId = _playerId;
    _disposed = true;
    _playerId = null;
    _textureId = null;

    if (playerId != null) {
      await MethodChannelAlphaVideo.instance.dispose(playerId);
    }

    _value.dispose();
  }

  int _requirePlayerId() {
    _ensureNotDisposed();
    final playerId = _playerId;
    if (playerId == null) {
      throw StateError(
        'AlphaVideoController.initialize() must complete first.',
      );
    }
    return playerId;
  }

  void _ensureNotInitialized() {
    if (_playerId != null) {
      throw StateError('Cannot change the source after initialize().');
    }
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('AlphaVideoController has been disposed.');
    }
  }
}

@immutable
class _AlphaVideoSource {
  const _AlphaVideoSource({
    required this.sourceType,
    required this.source,
    required this.layout,
    required this.loop,
    this.package,
  });

  final String sourceType;
  final String source;
  final String? package;
  final AlphaVideoLayout layout;
  final bool loop;

  _AlphaVideoSource copyWith({bool? loop}) {
    return _AlphaVideoSource(
      sourceType: sourceType,
      source: source,
      package: package,
      layout: layout,
      loop: loop ?? this.loop,
    );
  }
}
