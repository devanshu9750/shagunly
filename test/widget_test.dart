import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shagunly/app.dart';
import 'package:shagunly/services/service_locator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ServiceLocator.instance.resetForTest();
    await ServiceLocator.instance.init(forceLocal: true);
  });

  testWidgets('Home shows Shagunly brand', (tester) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();
    expect(find.text('Shagunly'), findsOneWidget);
    expect(find.text('Create your wishlist'), findsOneWidget);
  });
}
