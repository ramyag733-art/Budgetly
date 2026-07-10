import 'package:budgetly/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Budgetly App Integration Tests', () {
    testWidgets('Boot app and verify splash screen renders', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: BudgetlyApp()));

      // Verify that the splash screen message renders
      expect(find.text('Budgetly — Splash Screen'), findsOneWidget);
    });
  });
}
