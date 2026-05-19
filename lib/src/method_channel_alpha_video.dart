import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'alpha_video_layout.dart';

class MethodChannelAlphaVideo {
  MethodChannelAlphaVideo._();

  static final MethodChannelAlphaVideo instance = MethodChannelAlphaVideo._();

  @visibleForTesting
  static const MethodChannel channel = MethodChannel(
    'flutter_packed_alpha_video',
  );

  Future<AlphaVideoCreateResult> create({
    required String sourceType,
    required String source,
    required AlphaVideoLayout layout,
    required bool loop,
    String? package,
  }) async {
    final response = await channel
        .invokeMapMethod<String, Object?>('create', <String, Object?>{
          'sourceType': sourceType,
          'source': source,
          'assetPath': sourceType == 'asset' ? source : null,
          'filePath': sourceType == 'file' ? source : null,
          'package': package,
          'layout': layout.channelName,
          'loop': loop,
        });

    if (response == null) {
      throw StateError('Native create returned null.');
    }

    return AlphaVideoCreateResult.fromMap(response);
  }

  Future<void> play(int playerId) {
    return channel.invokeMethod<void>('play', <String, Object?>{
      'playerId': playerId,
    });
  }

  Future<void> pause(int playerId) {
    return channel.invokeMethod<void>('pause', <String, Object?>{
      'playerId': playerId,
    });
  }

  Future<void> stop(int playerId) {
    return channel.invokeMethod<void>('stop', <String, Object?>{
      'playerId': playerId,
    });
  }

  Future<void> seekTo(int playerId, Duration position) {
    return channel.invokeMethod<void>('seekTo', <String, Object?>{
      'playerId': playerId,
      'positionMillis': position.inMilliseconds,
    });
  }

  Future<void> setLooping(int playerId, bool looping) {
    return channel.invokeMethod<void>('setLooping', <String, Object?>{
      'playerId': playerId,
      'loop': looping,
    });
  }

  Future<void> dispose(int playerId) {
    return channel.invokeMethod<void>('dispose', <String, Object?>{
      'playerId': playerId,
    });
  }
}

@immutable
class AlphaVideoCreateResult {
  const AlphaVideoCreateResult({
    required this.playerId,
    required this.textureId,
    required this.size,
    required this.duration,
    required this.isMock,
  });

  factory AlphaVideoCreateResult.fromMap(Map<String, Object?> map) {
    final playerId = map['playerId'];
    final textureId = map['textureId'];
    final width = map['width'];
    final height = map['height'];
    final durationMillis = map['durationMillis'];

    if (playerId is! num) {
      throw FormatException(
        'Missing numeric playerId in native response: $map',
      );
    }

    return AlphaVideoCreateResult(
      playerId: playerId.toInt(),
      textureId: textureId is num ? textureId.toInt() : null,
      size: Size(
        width is num ? width.toDouble() : 0,
        height is num ? height.toDouble() : 0,
      ),
      duration: Duration(
        milliseconds: durationMillis is num ? durationMillis.toInt() : 0,
      ),
      isMock: map['isMock'] == true,
    );
  }

  final int playerId;
  final int? textureId;
  final Size size;
  final Duration duration;
  final bool isMock;
}
