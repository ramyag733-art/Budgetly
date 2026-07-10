import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:budgetly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:budgetly/features/goals/domain/entities/goal.dart';
import 'package:budgetly/features/goals/domain/entities/goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/add_goal_contribution.dart';
import 'package:budgetly/features/goals/domain/usecases/delete_goal.dart';
import 'package:budgetly/features/goals/domain/usecases/watch_goals.dart';
import 'goals_providers.dart';
import 'goal_list_state.dart';

class GoalListViewModel extends StateNotifier<GoalListState> {
  final Ref _ref;
  final WatchGoals _watchGoals;
  final DeleteGoal _deleteGoal;
  final AddGoal _addGoal;

  StreamSubscription<List<Goal>>? _goalsSub;
  String? _currentUserId;

  GoalListViewModel({
    required Ref ref,
    required WatchGoals watchGoals,
    required DeleteGoal deleteGoal,
    required AddGoal addGoal,
  }) : _ref = ref,
       _watchGoals = watchGoals,
       _deleteGoal = deleteGoal,
       _addGoal = addGoal,
       super(GoalListState.initial()) {
    _listenToAuth();
    _handleAuthState(ref.read(authStateProvider));
  }

  void _listenToAuth() {
    _ref.listen<AuthState>(authStateProvider, (previous, next) {
      _handleAuthState(next);
    });
  }

  void _handleAuthState(AuthState authState) {
    authState.when(
      loading: () => state = state.copyWith(isLoading: true),
      authenticated: (user) {
        if (_currentUserId == user.uid && _goalsSub != null) return;
        _currentUserId = user.uid;
        _initForUser(user.uid);
      },
      unauthenticated: () {
        _cancelSubscription();
        _currentUserId = null;
        state = GoalListState.initial();
      },
      error: (err, _) {
        _cancelSubscription();
        _currentUserId = null;
        state = state.copyWith(isLoading: false, errorMessage: err.toString());
      },
    );
  }

  void _initForUser(String userId) {
    state = state.copyWith(isLoading: true, clearError: true);
    _cancelSubscription();

    _goalsSub = _watchGoals(userId).listen(
      (list) {
        state = state.copyWith(goals: list, isLoading: false);
      },
      onError: (err) {
        state = state.copyWith(errorMessage: err.toString(), isLoading: false);
      },
    );
  }

  Future<void> removeGoal(String goalId) async {
    final goal = state.goals.where((g) => g.id == goalId).firstOrNull;
    if (goal == null) return;

    // Get active contributions so we can restore them if undone
    final repo = _ref.read(goalsRepositoryProvider);
    final contributions = await repo.watchContributions(goalId).first;

    final result = await _deleteGoal(goalId);
    result.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) {
        // Also soft-delete all matched contributions in database
        for (final c in contributions) {
          repo.deleteContribution(c.id);
        }
        state = state.copyWith(
          lastDeleted: goal,
          lastDeletedContributions: contributions,
        );
      },
    );
  }

  Future<void> undoDelete() async {
    final goal = state.lastDeleted;
    if (goal == null) return;

    final contributions = state.lastDeletedContributions ?? [];
    state = state.copyWith(clearLastDeleted: true);

    // 1. Re-add the goal
    final restoredGoal = goal.copyWith(
      isDeleted: false,
      updatedAt: DateTime.now(),
      pendingSync: true,
    );
    final goalResult = await _addGoal(restoredGoal);

    goalResult.fold(
      (failure) => state = state.copyWith(errorMessage: failure.message),
      (_) async {
        // 2. Re-add all contributions
        final repo = _ref.read(goalsRepositoryProvider);
        for (final c in contributions) {
          final restoredContribution = c.copyWith(
            pendingSync: true,
            updatedAt: DateTime.now(),
          );
          await repo.addContribution(restoredContribution);
        }

        // 3. Trigger progress update for parent goal status check
        final updateProgress = _ref.read(updateGoalProgressProvider);
        await updateProgress(restoredGoal.id);
      },
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void _cancelSubscription() {
    _goalsSub?.cancel();
    _goalsSub = null;
  }

  @override
  void dispose() {
    _cancelSubscription();
    super.dispose();
  }
}

final goalListViewModelProvider =
    StateNotifierProvider<GoalListViewModel, GoalListState>((ref) {
      return GoalListViewModel(
        ref: ref,
        watchGoals: ref.watch(watchGoalsProvider),
        deleteGoal: ref.watch(deleteGoalProvider),
        addGoal: ref.watch(addGoalProvider),
      );
    });
