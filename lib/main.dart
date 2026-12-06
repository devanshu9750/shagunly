import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app.dart';
import 'services/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await ServiceLocator.instance.init();
  runApp(const ShagunlyApp());
}
