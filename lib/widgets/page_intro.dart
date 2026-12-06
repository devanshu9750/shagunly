import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion.dart';

/// Black intro band used at the top of in-app pages.
class PageIntro extends StatelessWidget {
  const PageIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    this.body,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String? body;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.black,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        child: FadeSlideIn(
          duration: const Duration(milliseconds: 480),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow.toUpperCase(),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppTheme.yellowSoft,
                            letterSpacing: 1.4,
                            fontSize: 11,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.yellow,
                              ),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        body!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.parchment.withValues(alpha: 0.82),
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 16),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
