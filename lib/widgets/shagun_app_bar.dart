import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Compact black chrome with brass brand cue — Material surface, not default AppBar.
class ShagunAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShagunAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
  });

  final String title;
  final Widget? leading;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.black,
      elevation: 0,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                ?leading,
                const SizedBox(width: 4),
                Container(
                  width: 8,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.yellow,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.yellow,
                          fontFamily: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.fontFamily,
                        ),
                  ),
                ),
                ...?actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShagunBackButton extends StatelessWidget {
  const ShagunBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: AppTheme.yellow,
        hoverColor: AppTheme.yellow.withValues(alpha: 0.12),
      ),
      icon: const Icon(Icons.arrow_back),
    );
  }
}
