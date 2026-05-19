import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:flutter_packed_alpha_video/flutter_packed_alpha_video.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('native stub initializes controller', (
    WidgetTester tester,
  ) async {
    final controller = AlphaVideoController.asset(
      'assets/effects/sample_top_bottom_alpha.mp4',
    );

    await controller.initialize();

    expect(controller.currentValue.isInitialized, isTrue);
    expect(controller.currentValue.size.width, greaterThan(0));

    await controller.dispose();
  });
}
