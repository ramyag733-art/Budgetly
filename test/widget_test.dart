import 'package:budgetly/app/app.dart';
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

class MockAuthNotifier extends AuthNotifier {
  MockAuthNotifier(AuthenticationRepository repo) : super(repo);
}

void main() {
  testWidgets('BudgetlyApp renders splash screen', (WidgetTester tester) async {
    final mockRepo = MockAuthenticationRepository();
    // Stub authStateChanges to return an empty stream to avoid type errors in mock implementation
    when(
      () => mockRepo.authStateChanges(),
    ).thenAnswer((_) => const Stream.empty());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => MockAuthNotifier(mockRepo)),
        ],
        child: const BudgetlyApp(),
      ),
    );

    expect(find.text('Budgetly'), findsOneWidget);
  });
}
