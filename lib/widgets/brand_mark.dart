import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.compact = false,
    this.onDark = false,
  });

  final bool compact;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? AppTheme.yellow : AppTheme.black;
    return ScaleFadeIn(
      beginScale: 0.94,
      duration: const Duration(milliseconds: 700),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: compact ? 10 : 14,
            height: compact ? 28 : 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          SizedBox(width: compact ? 10 : 14),
          Flexible(
            child: Text(
              'Shagunly',
              style: (compact
                      ? Theme.of(context).textTheme.headlineMedium
                      : Theme.of(context).textTheme.displayLarge)
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
