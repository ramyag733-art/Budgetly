import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/authentication/domain/entities/user.dart'
    as auth;
import 'package:budgetly/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_repository_provider.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';
import 'package:budgetly/features/goals/domain/failures/goal_failure.dart';
import 'package:budgetly/features/goals/domain/repositories/goals_repository.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/update_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/update_goal_progress.dart';
import 'package:budgetly/features/goals/domain/usecases/watch_goals.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_contribution_view_model.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_form_view_model.dart';
import 'package:budgetly/features/goals/presentation/providers/goal_list_view_model.dart';
import 'package:budgetly/features/goals/presentation/providers/goals_providers.dart';

// Mocks
class MockWatchGoals extends Mock implements WatchGoals {}

class MockDeleteGoal extends Mock implements DeleteGoal {}

class MockAddGoal extends Mock implements AddGoal {}

class MockUpdateGoal extends Mock implements UpdateGoal {}

class MockAddGoalContribution extends Mock implements AddGoalContribution {}

class MockDeleteGoalContribution extends Mock
    implements DeleteGoalContribution {}

class MockUpdateGoalProgress extends Mock implements UpdateGoalProgress {}

class MockGoalsRepository extends Mock implements GoalsRepository {}

class MockAuthenticationRepository extends Mock
    implements AuthenticationRepository {}

class MockUser extends Mock implements auth.User {}

class FakeAuthNotifier extends AuthNotifier {
  FakeAuthNotifier(AuthenticationRepository repository, AuthState initialState)
    : super(repository) {
    state = initialState;
  }

  @override
  void _init() {}
}

void main() {
  late MockWatchGoals watchGoals;
  late MockDeleteGoal deleteGoal;
  late MockAddGoal addGoal;
  late MockUpdateGoal updateGoal;
  late MockAddGoalContribution addGoalContribution;
  late MockDeleteGoalContribution deleteGoalContribution;
  late MockUpdateGoalProgress updateGoalProgress;
  late MockGoalsRepository repository;
  late MockAuthenticationRepository authRepository;
  late MockUser mockUser;

  final testDate = DateTime(2026, 7, 7);
  final validGoal = Goal(
    id: 'g-123',
    userId: 'user-1',
    name: 'New Guitar',
    targetAmount: 800.0,
    iconKey: 'music',
    colorKey: '0xFF1390D8',
    status: 'active',
    updatedAt: testDate,
  );

  final validContribution = GoalContribution(
    id: 'c-1',
    goalId: 'g-123',
    amount: 150.0,
    date: testDate,
    updatedAt: testDate,
  );

  setUpAll(() {
    registerFallbackValue(validGoal);
    registerFallbackValue(validContribution);
  });

  setUp(() {
    watchGoals = MockWatchGoals();
    deleteGoal = MockDeleteGoal();
    addGoal = MockAddGoal();
    updateGoal = MockUpdateGoal();
    addGoalContribution = MockAddGoalContribution();
    deleteGoalContribution = MockDeleteGoalContribution();
    updateGoalProgress = MockUpdateGoalProgress();
    repository = MockGoalsRepository();
    authRepository = MockAuthenticationRepository();
    mockUser = MockUser();

    when(() => mockUser.uid).thenReturn('user-1');
    when(
      () => authRepository.authStateChanges(),
    ).thenAnswer((_) => Stream.value(mockUser));

    // Stubs
    when(() => watchGoals(any())).thenAnswer((_) => Stream.value([validGoal]));
    when(() => deleteGoal(any())).thenAnswer((_) async => const Right(null));
    when(() => addGoal(any())).thenAnswer((_) async => const Right(null));
    when(() => updateGoal(any())).thenAnswer((_) async => const Right(null));
    when(
      () => addGoalContribution(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => deleteGoalContribution(
        contributionId: any(named: 'contributionId'),
        goalId: any(named: 'goalId'),
      ),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => updateGoalProgress(any()),
    ).thenAnswer((_) async => const Right(null));

    when(
      () => repository.watchContributions(any()),
    ).thenAnswer((_) => Stream.value([validContribution]));
    when(
      () => repository.deleteContribution(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.addContribution(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  ProviderContainer createContainer({AuthState? initialAuthState}) {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepository),
        authStateProvider.overrideWith(
          (ref) => FakeAuthNotifier(
            authRepository,
            initialAuthState ?? AuthAuthenticated(mockUser),
          ),
        ),
        goalsRepositoryProvider.overrideWithValue(repository),
        watchGoalsProvider.overrideWithValue(watchGoals),
        deleteGoalProvider.overrideWithValue(deleteGoal),
        addGoalProvider.overrideWithValue(addGoal),
        updateGoalProvider.overrideWithValue(updateGoal),
        addGoalContributionProvider.overrideWithValue(addGoalContribution),
        deleteGoalContributionProvider.overrideWithValue(
          deleteGoalContribution,
        ),
        updateGoalProgressProvider.overrideWithValue(updateGoalProgress),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('GoalListViewModel Tests', () {
    test(
      'initializes and listens to active goals stream when authenticated',
      () async {
        final container = createContainer();
        // Instantiate provider
        container.read(goalListViewModelProvider);
        await Future.delayed(Duration.zero);

        // Read current state
        final state = container.read(goalListViewModelProvider);

        expect(state.isLoading, false);
        expect(state.goals.length, 1);
        expect(state.goals.first.name, 'New Guitar');
      },
    );

    test('removeGoal triggers soft-delete and saves backup for undo', () async {
      final container = createContainer();
      final vm = container.read(goalListViewModelProvider.notifier);
      await Future.delayed(Duration.zero);

      await vm.removeGoal('g-123');

      verify(() => deleteGoal('g-123')).called(1);
      expect(
        container.read(goalListViewModelProvider).lastDeleted?.name,
        'New Guitar',
      );
    });

    test('undoDelete calls addGoal to restore goal & contributions', () async {
      final container = createContainer();
      final vm = container.read(goalListViewModelProvider.notifier);
      await Future.delayed(Duration.zero);

      // Pre-populate lastDeleted state
      await vm.removeGoal('g-123');

      // Undo deletion
      await vm.undoDelete();

      verify(
        () =>
            addGoal(any(that: isA<Goal>().having((g) => g.id, 'id', 'g-123'))),
      ).called(1);
      verify(() => repository.addContribution(any())).called(1);
    });
  });

  group('GoalFormViewModel Tests', () {
    test('initializes with default entries in Add Mode', () {
      final container = createContainer();
      final state = container.read(goalFormViewModelProvider(null));

      expect(state.name, '');
      expect(state.targetAmount, '');
      expect(state.iconKey, 'laptop');
    });

    test('initializes with existing goal data in Edit Mode', () {
      final container = createContainer();
      final state = container.read(goalFormViewModelProvider(validGoal));

      expect(state.name, 'New Guitar');
      expect(state.targetAmount, '800.0');
      expect(state.iconKey, 'music');
    });

    test('validation blocks saving when name is empty', () async {
      final container = createContainer();
      final vm = container.read(goalFormViewModelProvider(null).notifier);

      await vm.save();

      final state = container.read(goalFormViewModelProvider(null));
      expect(state.errorMessage, 'Goal name cannot be empty.');
      expect(state.success, false);
    });

    test('saving triggers AddGoal usecase on valid input', () async {
      final container = createContainer();
      final vm = container.read(goalFormViewModelProvider(null).notifier);

      vm.updateName('New Laptop');
      vm.updateAmount('1200.00');

      await vm.save();

      final state = container.read(goalFormViewModelProvider(null));
      expect(state.errorMessage, isNull);
      expect(state.success, true);
      verify(() => addGoal(any())).called(1);
    });
  });

  group('GoalContributionViewModel Tests', () {
    test('submits valid contribution and calls log usecase', () async {
      final container = createContainer();
      final vm = container.read(
        goalContributionViewModelProvider('g-123').notifier,
      );

      vm.updateAmount('250.0');
      vm.updateNote('Savings deposit');

      await vm.submit();

      final state = container.read(goalContributionViewModelProvider('g-123'));
      expect(state.success, true);
      expect(state.errorMessage, isNull);
      verify(() => addGoalContribution(any())).called(1);
    });

    test('rejects negative or empty amounts', () async {
      final container = createContainer();
      final vm = container.read(
        goalContributionViewModelProvider('g-123').notifier,
      );

      vm.updateAmount('-10.0');
      await vm.submit();

      final state = container.read(goalContributionViewModelProvider('g-123'));
      expect(state.success, false);
      expect(state.errorMessage, isNotNull);
    });
  });
}
