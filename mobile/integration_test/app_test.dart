// On-device smoke test. Runs the real app (debug build => demo database).
//
//   flutter test integration_test -d <device-id>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tindako/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('offline price lookup on a real device', (tester) async {
    await app.main();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // The app may remember a previous language choice; accept either.
    final prices = find.text('Presyo').evaluate().isNotEmpty
        ? find.text('Presyo')
        : find.text('Prices');
    expect(prices, findsWidgets);
    expect(find.textContaining('DEMO MODE'), findsOneWidget);

    await tester.tap(prices.first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mantika');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('₱10.00'), findsOneWidget);
    expect(find.text('₱23.00'), findsOneWidget);
    expect(find.text('₱45.00'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'bigas');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('₱55.00'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'DEMO-NOODLE-001');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(find.text('Pancit Canton'), findsOneWidget);
  });
}
