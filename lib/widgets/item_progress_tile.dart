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
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      title: Text(item.title, style: theme.textTheme.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.description != null && item.description!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.description!),
          ],
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: item.progress,
              minHeight: 8,
              backgroundColor: Colors.black12,
              color: item.isFullyFunded ? Colors.green : AppTheme.yellowDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '₹${item.fundedAmount.toStringAsFixed(0)} of '
            '₹${item.targetAmount.toStringAsFixed(0)}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
      trailing: trailing,
      isThreeLine: true,
    );
  }
}
