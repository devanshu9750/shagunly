import 'package:material_ui/material_ui.dart';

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(message!),
            ],
          ],
        ),
      );
    }

    final icon = kind == StatusViewKind.error
        ? Icons.error_outline
        : Icons.inbox_outlined;
    final color = kind == StatusViewKind.error
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return ResponsiveCenter(
      maxWidth: 480,
      child: Column(
        children: [
          const SizedBox(height: 48),
          Icon(icon, size: 56, color: color),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 8),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
