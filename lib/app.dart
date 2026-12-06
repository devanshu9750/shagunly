import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class ShagunlyApp extends StatefulWidget {
  const ShagunlyApp({super.key});

  @override
  State<ShagunlyApp> createState() => _ShagunlyAppState();
}

class _ShagunlyAppState extends State<ShagunlyApp> {
  late final GoRouter _router = createAppRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Shagunly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
