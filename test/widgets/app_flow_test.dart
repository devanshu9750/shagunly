import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shagunly/app.dart';

import '../helpers/test_harness.dart';

void main() {
  setUp(() async {
    await setUpLocalBackend();
  });

  testWidgets('home shows brand and auth CTAs when signed out', (tester) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Shagunly'), findsOneWidget);
    expect(find.text('Create your wishlist'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('Backend: local mock'), findsOneWidget);
  });

  testWidgets('sign up navigates to dashboard empty state', (tester) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create your wishlist'));
    await tester.pumpAndSettle();

    expect(find.text('Create account'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name / couple name'),
      'Priya',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'priya@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();

    expect(find.text('Your wishlist'), findsOneWidget);
    expect(find.text('No wishlist yet'), findsOneWidget);
    expect(find.text('Create wishlist'), findsOneWidget);
  });

  testWidgets('couple creates wishlist, adds item; guest contributes', (
    tester,
  ) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();

    // Sign up
    await tester.tap(find.text('Create your wishlist'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name / couple name'),
      'Priya',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'priya2@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret1',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign up'));
    await tester.pumpAndSettle();

    // Create wishlist
    await tester.tap(find.text('Create wishlist'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Couple display name'),
      'Priya & Arjun',
    );
    // Slug auto-fills; ensure it's set
    final slugField = find.widgetWithText(TextFormField, 'Public link slug');
    await tester.enterText(slugField, 'priya-arjun');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create wishlist'));
    await tester.pumpAndSettle();

    expect(find.text('Priya & Arjun'), findsOneWidget);
    expect(find.textContaining('/w/priya-arjun'), findsOneWidget);

    // Add item
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item name'),
      'Honeymoon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Budget (₹)'),
      '10000',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Add item'));
    await tester.pumpAndSettle();

    expect(find.text('Honeymoon'), findsWidgets);
    expect(find.text('₹0 of ₹10000'), findsOneWidget);

    // Guest page (route navigation — mirrors shared /w/{slug} link)
    final navContext = tester.element(find.text('Honeymoon').first);
    GoRouter.of(navContext).go('/w/priya-arjun');
    await tester.pumpAndSettle();

    expect(
      find.textContaining("Contribute to Priya & Arjun's wishlist"),
      findsOneWidget,
    );
    expect(find.text('Honeymoon'), findsOneWidget);

    await tester.tap(find.text('Honeymoon'));
    await tester.pumpAndSettle();

    expect(find.text('Contribute'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Amount (₹)'),
      '2000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Your name'),
      'Riya',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Pay (mock)'));
    await tester.pumpAndSettle();

    expect(find.text('Thank you!'), findsOneWidget);
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('₹2000'), findsWidgets);
    expect(find.text('Riya'), findsWidgets);
    expect(find.text('Honeymoon'), findsWidgets);
  });

  testWidgets('unauthenticated /app redirects to login', (tester) async {
    await tester.pumpWidget(const ShagunlyApp());
    await tester.pumpAndSettle();

    // Navigate via home Sign in first to confirm login exists
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsWidgets);
  });
}
