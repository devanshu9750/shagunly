import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'illustrations.dart';
import 'motion.dart';
import 'responsive_center.dart';

enum StatusViewKind { loading, empty, error }

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  const StatusView.loading({super.key, this.message})
      : kind = StatusViewKind.loading,
        title = 'Loading',
        actionLabel = null,
        onAction = null;

  const StatusView.empty({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = StatusViewKind.empty;

  const StatusView.error({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : kind = StatusViewKind.error;

  final StatusViewKind kind;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    if (kind == StatusViewKind.loading) {
      return Center(
        child: FadeSlideIn(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppTheme.yellowDark,
                  backgroundColor: AppTheme.line,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 18),
                Text(
                  message!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      );
    }

    final isError = kind == StatusViewKind.error;

    return ResponsiveCenter(
      maxWidth: 480,
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
      child: FadeSlideIn(
        child: Column(
          children: [
            ScaleFadeIn(
              child: isError
                  ? const ErrorStateIllustration()
                  : const EmptyStateIllustration(),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.muted,
                    ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 28),
              PressableScale(
                child: FilledButton(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(180, 48),
                  ),
                  child: Text(actionLabel!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
