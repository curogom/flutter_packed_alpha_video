import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_packed_alpha_video/flutter_packed_alpha_video.dart';
import 'package:flutter_packed_alpha_video/src/method_channel_alpha_video.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannelAlphaVideo.channel, null);
  });

  test('AlphaVideoValue starts uninitialized', () {
    const value = AlphaVideoValue.uninitialized();

    expect(value.isInitialized, isFalse);
    expect(value.isPlaying, isFalse);
    expect(value.duration, Duration.zero);
    expect(value.size, Size.zero);
  });

  test('AlphaVideoController wires method channel calls', () async {
    final calls = <String>[];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MethodChannelAlphaVideo.channel, (
          call,
        ) async {
          calls.add(call.method);
          switch (call.method) {
            case 'create':
              return <String, Object?>{
                'playerId': 7,
                'textureId': null,
                'width': 320,
                'height': 180,
                'durationMillis': 2000,
                'isMock': true,
              };
            case 'play':
            case 'pause':
            case 'seekTo':
            case 'setLooping':
            case 'stop':
            case 'dispose':
              return null;
            default:
              throw MissingPluginException('Unexpected method ${call.method}');
          }
        });

    final controller = AlphaVideoController.asset(
      'assets/effects/sample_top_bottom_alpha.mp4',
      loop: true,
    );

    await controller.initialize();
    expect(controller.currentValue.isInitialized, isTrue);
    expect(controller.currentValue.size, const Size(320, 180));

    await controller.play();
    expect(controller.currentValue.isPlaying, isTrue);

    await controller.pause();
    expect(controller.currentValue.isPlaying, isFalse);

    await controller.seekTo(const Duration(milliseconds: 500));
    expect(controller.currentValue.position, const Duration(milliseconds: 500));

    await controller.setLooping(false);
    await controller.stop();
    await controller.dispose();

    expect(calls, <String>[
      'create',
      'play',
      'pause',
      'seekTo',
      'setLooping',
      'stop',
      'dispose',
    ]);
  });
}
