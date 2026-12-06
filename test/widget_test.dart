import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_harness.dart';

void main() {
  setUp(() async {
    await setUpLocalBackend();
  });

  testWidgets('Home shows Shagunly brand', (tester) async {
    await pumpShagunlyApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('Shagunly'), findsOneWidget);
    expect(find.text('Create your wishlist'), findsOneWidget);
  });
}
