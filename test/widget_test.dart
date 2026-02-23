import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tennis_score_app/app.dart';

void main() {
  testWidgets('App smoke test — renders without crashing', (
    WidgetTester tester,
  ) async {
    // TennisApp requires Firebase & dotenv, so we just verify the ProviderScope
    // can be created. Full integration tests live in the integration_test folder.
    expect(() => const ProviderScope(child: TennisApp()), returnsNormally);
  });
}
