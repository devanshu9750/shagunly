import 'package:flutter_test/flutter_test.dart';
import 'package:shagunly/app.dart';

import 'helpers/test_harness.dart';

void main() {
  setUp(() async {
    await setUpLocalBackend();
  });

  testWidgets('Home shows Shagunly brand', (tester) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();
    expect(find.text('Shagunly'), findsOneWidget);
    expect(find.text('Create your wishlist'), findsOneWidget);
  });
}
