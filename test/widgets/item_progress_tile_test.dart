import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shagunly/models/wishlist_item.dart';
import 'package:shagunly/theme/app_theme.dart';
import 'package:shagunly/widgets/item_progress_tile.dart';

void main() {
  testWidgets('shows title, amounts, and description', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ItemProgressTile(
            item: const WishlistItem(
              id: '1',
              title: 'Honeymoon',
              description: 'Bali',
              targetAmount: 10000,
              fundedAmount: 2500,
              sortOrder: 0,
            ),
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Honeymoon'), findsOneWidget);
    expect(find.text('Bali'), findsOneWidget);
    expect(find.text('₹2500 of ₹10000'), findsOneWidget);

    await tester.tap(find.byType(ItemProgressTile));
    expect(tapped, isTrue);
  });
}
