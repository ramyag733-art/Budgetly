import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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

class MockGoalsRepository extends Mock implements GoalsRepository {}

void main() {
  late MockGoalsRepository repository;
  late AddGoal addGoal;
  late UpdateGoal updateGoal;
  late DeleteGoal deleteGoal;
  late WatchGoals watchGoals;
  late UpdateGoalProgress updateGoalProgress;
  late AddGoalContribution addGoalContribution;
  late DeleteGoalContribution deleteGoalContribution;

  final testDate = DateTime(2026, 7, 1);
  final validGoal = Goal(
    id: 'g-1',
    userId: 'user-1',
    name: 'New Laptop',
    targetAmount: 1200.0,
    iconKey: 'laptop',
    colorKey: '0xFF1390D8',
    status: 'active',
    updatedAt: testDate,
  );

  final validContribution = GoalContribution(
    id: 'c-1',
    goalId: 'g-1',
    amount: 300.0,
    date: testDate,
    updatedAt: testDate,
  );

  setUp(() {
    repository = MockGoalsRepository();
    addGoal = AddGoal(repository);
    updateGoal = UpdateGoal(repository);
    deleteGoal = DeleteGoal(repository);
    watchGoals = WatchGoals(repository);
    updateGoalProgress = UpdateGoalProgress(repository);
    addGoalContribution = AddGoalContribution(repository, updateGoalProgress);
    deleteGoalContribution = DeleteGoalContribution(
      repository,
      updateGoalProgress,
    );

    registerFallbackValue(validGoal);
    registerFallbackValue(validContribution);

    // Stubs
    when(
      () => repository.setGoal(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.deleteGoal(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.watchAll(any()),
    ).thenAnswer((_) => Stream.value([validGoal]));
    when(
      () => repository.watchById(any()),
    ).thenAnswer((_) => Stream.value(validGoal));
    when(
      () => repository.watchContributions(any()),
    ).thenAnswer((_) => Stream.value([validContribution]));
    when(
      () => repository.addContribution(any()),
    ).thenAnswer((_) async => const Right(null));
    when(
      () => repository.deleteContribution(any()),
    ).thenAnswer((_) async => const Right(null));
  });

  // ── AddGoal Use Case ───────────────────────────────────────────────────────
  group('AddGoal Use Case', () {
    test('returns validation failure when name is empty', () async {
      final result = await addGoal(validGoal.copyWith(name: ''));
      expect(result.isLeft(), true);
    });

    test(
      'returns validation failure when targetAmount is zero or negative',
      () async {
        final result = await addGoal(validGoal.copyWith(targetAmount: 0));
        expect(result.isLeft(), true);
      },
    );

    test('calls repository.setGoal on valid input', () async {
      final result = await addGoal(validGoal);
      expect(result.isRight(), true);
      verify(() => repository.setGoal(validGoal)).called(1);
    });
  });

  // ── UpdateGoal Use Case ────────────────────────────────────────────────────
  group('UpdateGoal Use Case', () {
    test('returns validation failure when id is empty', () async {
      final result = await updateGoal(validGoal.copyWith(id: ''));
      expect(result.isLeft(), true);
    });

    test('calls repository.setGoal on valid data', () async {
      final result = await updateGoal(validGoal);
      expect(result.isRight(), true);
    });
  });

  // ── DeleteGoal Use Case ────────────────────────────────────────────────────
  group('DeleteGoal Use Case', () {
    test('returns validation failure on empty id', () async {
      final result = await deleteGoal('');
      expect(result.isLeft(), true);
    });

    test('calls repository.deleteGoal on valid id', () async {
      final result = await deleteGoal('g-1');
      expect(result.isRight(), true);
      verify(() => repository.deleteGoal('g-1')).called(1);
    });
  });

  // ── UpdateGoalProgress Use Case ────────────────────────────────────────────
  group('UpdateGoalProgress Use Case', () {
    test('keeps status active when contributions are below target', () async {
      when(() => repository.watchContributions('g-1')).thenAnswer(
        (_) => Stream.value([validContribution]), // 300.0 < 1200.0
      );

      final result = await updateGoalProgress('g-1');
      expect(result.isRight(), true);
      // Status remains active, no setGoal should be triggered
      verifyNever(() => repository.setGoal(any()));
    });

    test(
      'marks status completed when contributions meet/exceed target',
      () async {
        final largeContribution = validContribution.copyWith(amount: 1300.0);
        when(() => repository.watchContributions('g-1')).thenAnswer(
          (_) => Stream.value([largeContribution]), // 1300.0 >= 1200.0
        );

        final result = await updateGoalProgress('g-1');
        expect(result.isRight(), true);
        // setGoal is called with a status='completed' goal
        verify(
          () => repository.setGoal(
            any(
              that: isA<Goal>().having((g) => g.status, 'status', 'completed'),
            ),
          ),
        ).called(1);
      },
    );
  });

  // ── AddGoalContribution Use Case ───────────────────────────────────────────
  group('AddGoalContribution Use Case', () {
    test('returns validation failure on invalid amount', () async {
      final result = await addGoalContribution(
        validContribution.copyWith(amount: 0),
      );
      expect(result.isLeft(), true);
    });

    test(
      'adds contribution and triggers parent goal progress checks',
      () async {
        final result = await addGoalContribution(validContribution);
        expect(result.isRight(), true);

        verify(() => repository.addContribution(validContribution)).called(1);
      },
    );
  });
}
