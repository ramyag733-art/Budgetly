import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class WatchGoals {
  final GoalsRepository _repository;
  const WatchGoals(this._repository);

  Stream<List<Goal>> call(String userId) {
    return _repository.watchAll(userId);
  }
}
