import 'package:material_ui/material_ui.dart';

import '../models/wishlist_item.dart';
import '../theme/app_theme.dart';

class ItemProgressTile extends StatelessWidget {
  const ItemProgressTile({
    super.key,
    required this.item,
    this.onTap,
    this.trailing,
  });

  final WishlistItem item;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleMedium),
                  if (item.description != null &&
                      item.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(item.description!, style: theme.textTheme.bodyMedium),
                  ],
                  const SizedBox(height: 10),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: item.progress),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFD7E4DF),
                          color: item.isFullyFunded
                              ? AppTheme.funded
                              : AppTheme.yellowDark,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹${item.fundedAmount.toStringAsFixed(0)} of '
                    '₹${item.targetAmount.toStringAsFixed(0)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
