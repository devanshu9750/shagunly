import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shagunly/app.dart';
import 'package:shagunly/services/service_locator.dart';
import 'package:shagunly/signals/auth_signals.dart';
import 'package:shagunly/signals/couple_signals.dart';
import 'package:shagunly/signals/guest_signals.dart';

Future<void> setUpLocalBackend() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  SharedPreferences.setMockInitialValues({});
  resetAuthSignalsForTest();
  resetCoupleSignalsForTest();
  resetGuestSignalsForTest();
  ServiceLocator.instance.resetForTest();
  await ServiceLocator.instance.init(forceLocal: true);
}

/// Pumps the app with a roomy surface and animations disabled.
Future<void> pumpShagunlyApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1280, 900));
  addTearDown(() async {
    await tester.binding.setSurfaceSize(null);
  });
  await tester.pumpWidget(
    const MediaQuery(
      data: MediaQueryData(
        disableAnimations: true,
        size: Size(1280, 900),
      ),
      child: ShagunlyApp(),
    ),
  );
}
