import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_packed_alpha_video_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('flutter_packed_alpha_video');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'create':
              return <String, Object?>{
                'playerId': 1,
                'textureId': null,
                'width': 320,
                'height': 180,
                'durationMillis': 2000,
                'isMock': true,
              };
            case 'play':
            case 'pause':
            case 'stop':
            case 'seekTo':
            case 'setLooping':
            case 'dispose':
              return null;
            default:
              throw MissingPluginException('Unexpected method ${call.method}');
          }
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('renders packed alpha demo controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Live Commerce'), findsOneWidget);
    expect(find.byIcon(Icons.stop), findsOneWidget);
    expect(find.byIcon(Icons.repeat), findsOneWidget);
  });
}
