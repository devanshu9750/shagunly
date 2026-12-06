import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shagunly/services/service_locator.dart';
import 'package:shagunly/signals/auth_signals.dart';
import 'package:shagunly/signals/couple_signals.dart';
import 'package:shagunly/signals/guest_signals.dart';

Future<void> setUpLocalBackend() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  resetAuthSignalsForTest();
  resetCoupleSignalsForTest();
  resetGuestSignalsForTest();
  ServiceLocator.instance.resetForTest();
  await ServiceLocator.instance.init(forceLocal: true);
}
